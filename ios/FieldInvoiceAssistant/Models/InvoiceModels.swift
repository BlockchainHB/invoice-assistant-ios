import Foundation

enum MatchConfidence: String, Codable {
    case high
    case medium
    case low
}

enum VoiceState: String {
    case idle = "Ready"
    case listening = "Listening"
    case thinking = "Thinking"
    case toolRunning = "Checking calendar"
    case readyToPreview = "Ready to preview"
    case sending = "Sending"
    case sent = "Sent"
    case error = "Needs attention"
}

struct CalendarMatch: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let startsAt: Date
    let endsAt: Date
    let attendeeName: String?
    let attendeeEmail: String?
    let confidence: MatchConfidence
    let reason: String
}

struct ChargeDetail: Identifiable, Codable, Equatable {
    let id: UUID
    var description: String
    var amountCents: Int
}

struct InvoiceDraft: Identifiable, Codable, Equatable {
    let id: UUID
    var recipientEmail: String
    var recipientName: String?
    var subject: String
    var emailBody: String
    var chargeDetails: [ChargeDetail]
    var dueDate: Date
    var paymentInstructions: String
    var calendarMatch: CalendarMatch?

    var totalCents: Int {
        chargeDetails.reduce(0) { $0 + $1.amountCents }
    }

    var isSendable: Bool {
        !recipientEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !emailBody.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !chargeDetails.isEmpty &&
        chargeDetails.allSatisfy { !$0.description.isEmpty && $0.amountCents > 0 }
    }
}

struct SendReceipt: Codable, Equatable {
    let messageId: String
    let sentAt: Date
}

struct PaymentNotice: Identifiable, Equatable {
    let id = UUID()
    let recipientEmail: String
    let amountCents: Int
    let followUpEmailsSent: Int
    let receivedAt: Date
}

struct RealtimeSessionStatus: Codable, Equatable {
    let id: String
    let model: String
    let expiresAt: Date?
}

struct ProfileDefaults: Equatable {
    var businessName = "Matt Rose Photography"
    var senderName = "Matt"
    var senderEmail = "matt@example.com"
    var paymentInstructions = "Please send e-transfer payment to matt@example.com. Include the invoice number in the message."
    var defaultDueDays = 7
}
