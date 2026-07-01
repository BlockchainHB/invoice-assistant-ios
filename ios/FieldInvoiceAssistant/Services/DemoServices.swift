import Foundation

struct DemoRealtimeSessionService: RealtimeSessionServing {
    func prepareSession() async throws -> RealtimeSessionStatus {
        RealtimeSessionStatus(
            id: "demo-realtime-session",
            model: "gpt-realtime-2",
            expiresAt: Calendar.current.date(byAdding: .minute, value: 10, to: Date())
        )
    }
}

struct DemoVoiceTranscriptionService: VoiceTranscriptionServing {
    func transcribe(audioData: Data, filename: String) async throws -> String {
        "Invoice Sarah and Daniel for today's engagement shoot: 650 for the session, 75 for travel, due in 7 days."
    }
}

struct DemoCalendarMatchService: CalendarMatchServing {
    func recentMatches() async throws -> [CalendarMatch] {
        let start = Calendar.current.date(bySettingHour: 15, minute: 0, second: 0, of: Date()) ?? Date()
        let consultStart = Calendar.current.date(bySettingHour: 17, minute: 30, second: 0, of: Date()) ?? Date()
        return [
            CalendarMatch(
                id: "demo-calendar-match",
                title: "3 PM engagement shoot",
                startsAt: start,
                endsAt: start.addingTimeInterval(60 * 60),
                attendeeName: "Sarah and Daniel",
                attendeeEmail: "sarah.daniel@example.com",
                confidence: .high,
                reason: "Matched by nearby time and attendee email."
            ),
            CalendarMatch(
                id: "demo-calendar-consult",
                title: "Wedding timeline consult",
                startsAt: consultStart,
                endsAt: consultStart.addingTimeInterval(30 * 60),
                attendeeName: "Maya Chen",
                attendeeEmail: "maya@example.com",
                confidence: .medium,
                reason: "Matched by today's calendar."
            )
        ]
    }
}

struct DemoInvoiceDraftService: InvoiceDraftServing {
    func prepareDraft(transcript: String, calendarMatch: CalendarMatch, profile: ProfileDefaults) async throws -> InvoiceDraft {
        let dueDate = Calendar.current.date(byAdding: .day, value: profile.defaultDueDays, to: Date()) ?? Date()
        let charges = [
            ChargeDetail(id: UUID(), description: "Engagement session", amountCents: 65000),
            ChargeDetail(id: UUID(), description: "Travel", amountCents: 7500)
        ]
        let total = charges.reduce(0) { $0 + $1.amountCents }
        let recipientName = calendarMatch.attendeeName ?? "Sarah and Daniel"

        return InvoiceDraft(
            id: UUID(),
            recipientEmail: calendarMatch.attendeeEmail ?? "",
            recipientName: recipientName,
            subject: "Invoice for \(calendarMatch.title)",
            emailBody: """
            Hi \(recipientName),

            Thanks again. I've attached the invoice for \(Self.currency(total)). Payment can be sent by e-transfer using the instructions on the PDF.

            Best,
            \(profile.senderName)
            """,
            chargeDetails: charges,
            dueDate: dueDate,
            paymentInstructions: profile.paymentInstructions,
            calendarMatch: calendarMatch
        )
    }

    private static func currency(_ cents: Int) -> String {
        (Double(cents) / 100).formatted(.currency(code: "CAD"))
    }
}

struct DemoGmailDeliveryService: GmailDeliveryServing {
    func send(draft: InvoiceDraft, pdfData: Data) async throws -> SendReceipt {
        try await Task.sleep(for: .milliseconds(900))
        return SendReceipt(messageId: "demo-\(draft.id.uuidString)", sentAt: Date())
    }
}
