import Foundation

@MainActor
protocol CalendarMatchServing {
    func recentMatches() async throws -> [CalendarMatch]
}

extension CalendarMatchServing {
    func recentMatch() async throws -> CalendarMatch {
        let matches = try await recentMatches()
        guard let match = matches.first else {
            throw CalendarMatchError.empty
        }
        return match
    }
}

enum CalendarMatchError: LocalizedError {
    case empty

    var errorDescription: String? {
        "No calendar events were found for today."
    }
}

@MainActor
protocol VoiceTranscriptionServing {
    func transcribe(audioData: Data, filename: String) async throws -> String
}

@MainActor
protocol RealtimeSessionServing {
    func prepareSession() async throws -> RealtimeSessionStatus
}

@MainActor
protocol InvoiceDraftServing {
    func prepareDraft(transcript: String, calendarMatch: CalendarMatch, profile: ProfileDefaults) async throws -> InvoiceDraft
}

@MainActor
protocol GmailDeliveryServing {
    func send(draft: InvoiceDraft, pdfData: Data) async throws -> SendReceipt
}

@MainActor
protocol PDFRenderServing {
    func render(draft: InvoiceDraft, profile: ProfileDefaults) throws -> Data
}
