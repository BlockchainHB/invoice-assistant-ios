import Foundation

@MainActor
struct AppServices {
    var realtimeSessionService: RealtimeSessionServing
    var voiceTranscriptionService: VoiceTranscriptionServing
    var calendarMatchService: CalendarMatchServing
    var invoiceDraftService: InvoiceDraftServing
    var gmailDeliveryService: GmailDeliveryServing
    var pdfRenderService: PDFRenderServing

    static let demo = AppServices(
        realtimeSessionService: DemoRealtimeSessionService(),
        voiceTranscriptionService: DemoVoiceTranscriptionService(),
        calendarMatchService: DemoCalendarMatchService(),
        invoiceDraftService: DemoInvoiceDraftService(),
        gmailDeliveryService: DemoGmailDeliveryService(),
        pdfRenderService: InvoicePDFRenderer()
    )

    static func backend(baseURL: URL) -> AppServices {
        let client = BackendAPIClient(baseURL: baseURL)
        return AppServices(
            realtimeSessionService: client,
            voiceTranscriptionService: client,
            calendarMatchService: client,
            invoiceDraftService: client,
            gmailDeliveryService: client,
            pdfRenderService: InvoicePDFRenderer()
        )
    }
}
