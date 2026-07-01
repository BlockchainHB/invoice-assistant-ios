import Foundation

enum BackendError: Error, LocalizedError {
    case invalidResponse
    case emptyCalendar

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "The backend returned an unexpected response."
        case .emptyCalendar:
            "No recent calendar match was found."
        }
    }
}

struct BackendAPIClient: RealtimeSessionServing, VoiceTranscriptionServing, CalendarMatchServing, InvoiceDraftServing, GmailDeliveryServing {
    let baseURL: URL
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL) {
        self.baseURL = baseURL
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
    }

    func prepareSession() async throws -> RealtimeSessionStatus {
        let response: RealtimeSessionResponse = try await post("/realtime/session", body: EmptyBody())
        return RealtimeSessionStatus(
            id: response.id ?? response.clientSecret?.id ?? "realtime-session",
            model: response.model ?? response.session?.model ?? "gpt-realtime-2",
            expiresAt: response.expiresAtDate
        )
    }

    func transcribe(audioData: Data, filename: String) async throws -> String {
        let request = VoiceTranscriptionRequest(
            audioBase64: audioData.base64EncodedString(),
            filename: filename
        )
        let response: VoiceTranscriptionResponse = try await post("/voice/transcribe", body: request)
        return response.text
    }

    func recentMatches() async throws -> [CalendarMatch] {
        let response: CalendarResponse = try await get("/calendar/recent")
        guard !response.matches.isEmpty else {
            throw BackendError.emptyCalendar
        }
        return response.matches
    }

    func prepareDraft(transcript: String, calendarMatch: CalendarMatch, profile: ProfileDefaults) async throws -> InvoiceDraft {
        let request = PrepareInvoiceRequest(
            transcript: transcript,
            calendarMatch: calendarMatch,
            paymentInstructions: profile.paymentInstructions
        )
        let response: InvoiceResponse = try await post("/invoices/prepare", body: request)
        return response.draft
    }

    func send(draft: InvoiceDraft, pdfData: Data) async throws -> SendReceipt {
        let request = SendInvoiceRequest(
            approved: true,
            recipientEmail: draft.recipientEmail,
            subject: draft.subject,
            emailBody: draft.emailBody,
            pdfBase64: pdfData.base64EncodedString(),
            filename: "invoice-\(draft.id.uuidString.prefix(8)).pdf"
        )
        let response: SendResponse = try await post("/gmail/send", body: request)
        return SendReceipt(messageId: response.messageId, sentAt: response.sentAt)
    }

    private func get<Response: Decodable>(_ path: String) async throws -> Response {
        let (data, response) = try await URLSession.shared.data(from: baseURL.appending(path: path))
        guard (response as? HTTPURLResponse)?.statusCode ?? 500 < 400 else {
            throw BackendError.invalidResponse
        }
        return try decoder.decode(Response.self, from: data)
    }

    private func post<Request: Encodable, Response: Decodable>(_ path: String, body: Request) async throws -> Response {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode ?? 500 < 400 else {
            throw BackendError.invalidResponse
        }
        return try decoder.decode(Response.self, from: data)
    }
}

private struct CalendarResponse: Decodable {
    let matches: [CalendarMatch]
}

private struct EmptyBody: Encodable {}

private struct VoiceTranscriptionRequest: Encodable {
    let audioBase64: String
    let filename: String
}

private struct VoiceTranscriptionResponse: Decodable {
    let text: String
}

private struct RealtimeSessionResponse: Decodable {
    let id: String?
    let model: String?
    let expiresAt: Int?
    let expiresAtCamel: Int?
    let clientSecret: ClientSecret?
    let session: Session?

    enum CodingKeys: String, CodingKey {
        case id
        case model
        case expiresAt = "expires_at"
        case expiresAtCamel = "expiresAt"
        case clientSecret = "client_secret"
        case session
    }

    var expiresAtDate: Date? {
        if let timestamp = expiresAt ?? expiresAtCamel {
            return Date(timeIntervalSince1970: TimeInterval(timestamp))
        }
        return nil
    }

    struct ClientSecret: Decodable {
        let id: String?
    }

    struct Session: Decodable {
        let model: String?
    }
}

private struct InvoiceResponse: Decodable {
    let draft: InvoiceDraft
}

private struct PrepareInvoiceRequest: Encodable {
    let transcript: String
    let calendarMatch: CalendarMatch
    let paymentInstructions: String
}

private struct SendInvoiceRequest: Encodable {
    let approved: Bool
    let recipientEmail: String
    let subject: String
    let emailBody: String
    let pdfBase64: String
    let filename: String
}

private struct SendResponse: Decodable {
    let messageId: String
    let sentAt: Date
}
