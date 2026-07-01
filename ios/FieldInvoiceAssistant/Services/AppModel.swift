import Foundation
import Observation
import UserNotifications

@MainActor
@Observable
final class AppModel {
    private static let defaultBackendBaseURL = "http://localhost:8787"

    var voiceState: VoiceState = .idle
    var statusLine = "Ready to listen after the meeting."
    var transcript = ""
    var calendarMatch: CalendarMatch?
    var calendarEvents: [CalendarMatch] = []
    var invoiceDraft: InvoiceDraft?
    var sendReceipt: SendReceipt?
    var paymentNotice: PaymentNotice?
    var followUpEmailsSent = 0
    var expectedFollowUpEmails = 2
    var errorMessage: String?
    var profile = ProfileDefaults()
    var backendBaseURL = AppModel.defaultBackendBaseURL
    var googleConnected = false
    var realtimeSessionStatus: RealtimeSessionStatus?

    var services: AppServices

    @ObservationIgnored private let voiceRecorder = VoiceRecorder()
    @ObservationIgnored private let paymentNotifications = PaymentNotificationService()
    @ObservationIgnored private let notificationDelegate = PaymentNotificationDelegate()

    init(services: AppServices? = nil) {
        UNUserNotificationCenter.current().delegate = notificationDelegate

        if let services {
            self.services = services
        } else if let url = URL(string: Self.defaultBackendBaseURL) {
            self.services = .backend(baseURL: url)
        } else {
            self.services = .demo
        }
    }

    var googleAuthURL: URL? {
        URL(string: "\(backendBaseURL)/auth/google")
    }

    func updateBackendBaseURL(_ value: String) {
        backendBaseURL = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = URL(string: backendBaseURL) {
            services = .backend(baseURL: url)
            statusLine = "Ready to listen after the meeting."
        }
    }

    func handleDeepLink(_ url: URL) {
        guard url.scheme == "fieldinvoiceassistant" else { return }
        if URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems?
            .contains(where: { $0.name == "connected" && $0.value == "google" }) == true {
            googleConnected = true
            statusLine = "Google is connected. Calendar Match and Gmail Delivery can use the backend."
        }
    }

    @MainActor
    func refreshCalendarEvents() async {
        do {
            let matches = try await services.calendarMatchService.recentMatches()
            calendarEvents = matches
            calendarMatch = bestCalendarMatch(from: matches)
        } catch {
            calendarEvents = []
        }
    }

    @MainActor
    func startVoiceIntake() async {
        errorMessage = nil
        sendReceipt = nil
        paymentNotice = nil
        followUpEmailsSent = 0
        invoiceDraft = nil
        transcript = ""
        realtimeSessionStatus = nil

        guard await voiceRecorder.requestAuthorization() else {
            voiceState = .error
            errorMessage = "Microphone permission is needed to listen."
            statusLine = "Enable microphone access for Field Invoice Assistant."
            return
        }

        do {
            try voiceRecorder.start()
            voiceState = .listening
            statusLine = "Listening. Say the invoice details out loud."
        } catch {
            voiceState = .error
            errorMessage = error.localizedDescription
            statusLine = "I could not start the microphone."
        }
    }

    @MainActor
    func finishVoiceIntake() async {
        guard let recording = voiceRecorder.stop() else {
            voiceState = .error
            errorMessage = "I could not read the recording."
            statusLine = "Tap Start and speak again."
            return
        }

        do {
            voiceState = .thinking
            statusLine = "Transcribing your note."
            transcript = try await services.voiceTranscriptionService.transcribe(
                audioData: recording.data,
                filename: recording.filename
            )
        } catch {
            voiceState = .error
            errorMessage = error.localizedDescription
            statusLine = "Tap Start and speak again."
            return
        }

        guard !transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            voiceState = .error
            errorMessage = "I did not catch any invoice details."
            statusLine = "Tap Start and speak again."
            return
        }

        await prepareInvoiceFromTranscript()
    }

    @MainActor
    func cancelVoiceIntake() {
        _ = voiceRecorder.stop()
        voiceState = .idle
        statusLine = "Ready to listen after the meeting."
    }

    @MainActor
    private func prepareInvoiceFromTranscript() async {
        voiceState = .listening
        statusLine = "Got it. Checking the calendar."

        voiceState = .toolRunning

        do {
            realtimeSessionStatus = try await services.realtimeSessionService.prepareSession()

            statusLine = "Checking your calendar."
            let matches = calendarEvents.isEmpty ? try await services.calendarMatchService.recentMatches() : calendarEvents
            calendarEvents = matches
            guard let match = bestCalendarMatch(from: matches) else {
                throw BackendError.emptyCalendar
            }
            calendarMatch = match
            statusLine = "I found \(match.attendeeName ?? "the client") from your \(match.title)."

            try? await Task.sleep(for: .milliseconds(500))
            voiceState = .thinking
            statusLine = "Building invoice preview."

            let draft = try await services.invoiceDraftService.prepareDraft(
                transcript: transcript,
                calendarMatch: match,
                profile: profile
            )
            invoiceDraft = draft
            voiceState = .readyToPreview
            statusLine = "Preview is ready. Check the invoice before sending."
        } catch {
            voiceState = .error
            errorMessage = error.localizedDescription
            statusLine = "I need one detail before I can prepare the invoice."
        }
    }

    private func bestCalendarMatch(from matches: [CalendarMatch]) -> CalendarMatch? {
        let now = Date()
        return matches.min { lhs, rhs in
            calendarDistance(lhs, from: now) < calendarDistance(rhs, from: now)
        }
    }

    private func calendarDistance(_ match: CalendarMatch, from date: Date) -> TimeInterval {
        if match.startsAt <= date && date <= match.endsAt {
            return 0
        }
        return min(abs(match.startsAt.timeIntervalSince(date)), abs(match.endsAt.timeIntervalSince(date)))
    }

    @MainActor
    func sendApprovedInvoice(pdfData: Data, followUpEmailsBeforePaid: Int) async {
        guard let invoiceDraft else { return }
        errorMessage = nil
        paymentNotice = nil
        followUpEmailsSent = 0
        expectedFollowUpEmails = max(0, followUpEmailsBeforePaid)
        voiceState = .sending
        statusLine = "Sending approved invoice through Gmail."

        do {
            sendReceipt = try await services.gmailDeliveryService.send(draft: invoiceDraft, pdfData: pdfData)
            voiceState = .sent
            statusLine = "Invoice sent to \(invoiceDraft.recipientEmail)."
            Task {
                await simulatePaymentReceived(for: invoiceDraft, followUpEmailsBeforePaid: expectedFollowUpEmails)
            }
        } catch {
            voiceState = .error
            errorMessage = error.localizedDescription
            statusLine = "Gmail send failed. The preview is still intact."
        }
    }

    func dismissPaymentNotice() {
        paymentNotice = nil
    }

    private func simulatePaymentReceived(for draft: InvoiceDraft, followUpEmailsBeforePaid: Int) async {
        if followUpEmailsBeforePaid == 0 {
            try? await Task.sleep(for: .seconds(1))
        } else {
            for index in 1...followUpEmailsBeforePaid {
                try? await Task.sleep(for: .seconds(1))
                followUpEmailsSent = index
                statusLine = "Follow-up email \(index) sent for \(draft.recipientEmail)."
            }
            try? await Task.sleep(for: .seconds(1))
        }

        let notice = PaymentNotice(
            recipientEmail: draft.recipientEmail,
            amountCents: draft.totalCents,
            followUpEmailsSent: followUpEmailsBeforePaid,
            receivedAt: Date()
        )
        paymentNotice = notice
        statusLine = "Payment received from \(draft.recipientEmail)."
        await paymentNotifications.schedulePaymentReceived(for: notice)
    }
}
