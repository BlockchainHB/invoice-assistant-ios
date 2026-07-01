import SwiftUI

struct AIModeView: View {
    @Environment(AppModel.self) private var model
    @State private var showingPreview = false
    @State private var showingSettings = false
    @State private var showingCalendar = false

    var body: some View {
        @Bindable var model = model

        NavigationStack {
            ScrollView {
                VStack(alignment: .center, spacing: 20) {
                    if shouldShowStatusHeader {
                        statusHeader
                    }

                    paymentStatus
                    voiceControl
                    calendarSummary
                    transcriptBlock
                    sendReceipt
                    errorMessage
                }
                .padding(20)
            }
            .background(Color(.systemBackground))
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
            .sheet(isPresented: $showingPreview) {
                if let draft = model.invoiceDraft {
                    InvoicePreviewView(draft: draft)
                        .environment(model)
                }
            }
            .sheet(isPresented: $showingSettings) {
                AppSettingsView()
                    .environment(model)
            }
            .sheet(isPresented: $showingCalendar) {
                CalendarDayView(events: model.calendarEvents, selectedEventID: model.calendarMatch?.id)
                    .environment(model)
            }
            .onChange(of: model.invoiceDraft) { _, newValue in
                showingPreview = newValue != nil && model.voiceState == .readyToPreview
            }
            .onOpenURL { url in
                model.handleDeepLink(url)
            }
            .task {
                await model.refreshCalendarEvents()
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                showingCalendar = true
            } label: {
                Image(systemName: "calendar")
            }
            .accessibilityLabel("Calendar")
        }

        ToolbarItem(placement: .principal) {
            Text("Invoice Assistant")
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                showingSettings = true
            } label: {
                Image(systemName: "gearshape")
            }
            .accessibilityLabel("Settings")
        }
    }

    private var shouldShowStatusHeader: Bool {
        model.voiceState != .idle || model.paymentNotice != nil || model.followUpEmailsSent > 0
    }

    private var statusHeader: some View {
        Text(model.statusLine)
            .font(.callout)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(12)
            .glassSurface(cornerRadius: 8)
    }

    @ViewBuilder
    private var paymentStatus: some View {
        if let paymentNotice = model.paymentNotice {
            PaymentNoticeBanner(notice: paymentNotice) {
                model.dismissPaymentNotice()
            }
        } else if model.expectedFollowUpEmails > 0 && model.followUpEmailsSent > 0 {
            FollowUpProgressView(sent: model.followUpEmailsSent, expected: model.expectedFollowUpEmails)
        }
    }

    private var voiceControl: some View {
        VStack(spacing: 16) {
            VoiceOrbView(state: model.voiceState, iconName: iconName)

            VStack(spacing: 4) {
                Text(model.voiceState.rawValue)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(voiceSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .glassSurface(cornerRadius: 8, tint: Color.teal.opacity(0.08))
    }

    @ViewBuilder
    private var calendarSummary: some View {
        if !model.calendarEvents.isEmpty {
            CalendarEventsView(
                events: model.calendarEvents,
                selectedEventID: model.calendarMatch?.id
            ) {
                showingCalendar = true
            }
        }
    }

    private var transcriptBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Transcript", systemImage: "quote.bubble")
                .font(.headline)
                .foregroundStyle(.primary)

            Text(model.transcript.isEmpty ? "Your spoken invoice note will appear here." : model.transcript)
                .font(.body)
                .lineSpacing(3)
                .foregroundStyle(model.transcript.isEmpty ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .glassSurface(cornerRadius: 8, tint: Color.secondary.opacity(0.05))
        }
        .sectionSurface()
    }

    @ViewBuilder
    private var sendReceipt: some View {
        if let receipt = model.sendReceipt {
            SentReceiptView(receipt: receipt, email: model.invoiceDraft?.recipientEmail ?? "")
        }
    }

    @ViewBuilder
    private var errorMessage: some View {
        if let errorMessage = model.errorMessage {
            Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
                .font(.callout)
        }
    }

    private var bottomBar: some View {
        Group {
            if #available(iOS 26.0, *) {
                GlassEffectContainer(spacing: 12) {
                    bottomActions
                }
            } else {
                bottomActions
            }
        }
        .padding(16)
        .glassSurface(cornerRadius: 0)
    }

    private var bottomActions: some View {
        HStack(spacing: 12) {
            if model.voiceState == .listening {
                Button {
                    Task { await model.finishVoiceIntake() }
                } label: {
                    Label("Build invoice", systemImage: "doc.text.magnifyingglass")
                        .frame(maxWidth: .infinity)
                }
                .glassActionStyle(prominent: true)
                .controlSize(.large)

                Button {
                    model.cancelVoiceIntake()
                } label: {
                    Image(systemName: "xmark")
                        .frame(width: 44, height: 44)
                }
                .glassActionStyle()
                .controlSize(.large)
                .accessibilityLabel("Cancel listening")
            } else {
                Button {
                    Task { await model.startVoiceIntake() }
                } label: {
                    Label("Start", systemImage: "mic.fill")
                        .frame(maxWidth: .infinity)
                }
                .glassActionStyle(prominent: true)
                .controlSize(.large)
                .disabled(model.voiceState == .thinking || model.voiceState == .toolRunning || model.voiceState == .sending)

                Button {
                    showingPreview = model.invoiceDraft != nil
                } label: {
                    Label("Preview", systemImage: "doc.text")
                        .frame(maxWidth: .infinity)
                }
                .glassActionStyle()
                .controlSize(.large)
                .disabled(model.invoiceDraft == nil)
            }
        }
    }

    private var iconName: String {
        switch model.voiceState {
        case .idle, .readyToPreview:
            "mic.fill"
        case .listening:
            "waveform"
        case .thinking, .toolRunning:
            "sparkles"
        case .sending:
            "paperplane.fill"
        case .sent:
            "checkmark.circle.fill"
        case .error:
            "exclamationmark.triangle.fill"
        }
    }

    private var voiceSubtitle: String {
        switch model.voiceState {
        case .idle:
            "Tap Start after the meeting."
        case .listening:
            "Recording from the iPhone microphone."
        case .thinking:
            "Turning the voice note into invoice details."
        case .toolRunning:
            "Matching against today’s calendar."
        case .readyToPreview:
            "Review the invoice before sending."
        case .sending:
            "Sending through Gmail."
        case .sent:
            "Invoice sent."
        case .error:
            "Check the note below and try again."
        }
    }
}
