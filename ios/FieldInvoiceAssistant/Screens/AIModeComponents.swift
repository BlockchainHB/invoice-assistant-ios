import SwiftUI

struct VoiceOrbView: View {
    let state: VoiceState
    let iconName: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.teal.opacity(isActive ? 0.22 : 0.12), lineWidth: 20)
                .frame(width: 178, height: 178)

            Circle()
                .stroke(
                    AngularGradient(
                        colors: [
                            Color.teal,
                            Color.blue.opacity(0.85),
                            Color.green.opacity(0.8),
                            Color.teal
                        ],
                        center: .center
                    ),
                    lineWidth: isActive ? 7 : 5
                )
                .frame(width: 148, height: 148)
                .opacity(isActive ? 1 : 0.75)
                .symbolEffect(.pulse, options: .repeating, value: isActive)

            Circle()
                .fill(Color.teal.opacity(0.04))
                .frame(width: 118, height: 118)
                .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
                .glassSurface(cornerRadius: 59, tint: Color.teal.opacity(0.10), interactive: isActive)

            Image(systemName: iconName)
                .font(.system(size: 46, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isActive ? Color.teal : Color.primary)
                .symbolEffect(.pulse, options: .repeating, value: isActive)
        }
        .frame(width: 196, height: 196)
        .accessibilityLabel("Voice input")
    }

    private var isActive: Bool {
        state == .listening || state == .thinking || state == .toolRunning
    }
}

struct PaymentNoticeBanner: View {
    let notice: PaymentNotice
    let dismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.green)
                .padding(8)
                .glassSurface(cornerRadius: 16, tint: Color.green.opacity(0.10))

            VStack(alignment: .leading, spacing: 4) {
                Text("Payment received")
                    .font(.headline)
                Text("\(currency(notice.amountCents)) from \(notice.recipientEmail)")
                    .font(.callout)
                Text(receiptDetail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Dismiss payment notice")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: 8, tint: Color.green.opacity(0.14))
    }

    private var receiptDetail: String {
        if notice.followUpEmailsSent == 0 {
            return "Paid before any follow-up email."
        }
        if notice.followUpEmailsSent == 1 {
            return "Paid after 1 follow-up email."
        }
        return "Paid after \(notice.followUpEmailsSent) follow-up emails."
    }

    private func currency(_ cents: Int) -> String {
        (Double(cents) / 100).formatted(.currency(code: "CAD"))
    }
}

struct FollowUpProgressView: View {
    let sent: Int
    let expected: Int

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text("Waiting for payment")
                    .font(.headline)
                Text("\(sent) of \(expected) follow-up emails sent")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: "envelope.badge")
                .foregroundStyle(Color.teal)
                .padding(8)
                .glassSurface(cornerRadius: 16, tint: Color.teal.opacity(0.10))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: 8)
    }
}

struct SentReceiptView: View {
    let receipt: SendReceipt
    let email: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text("Invoice sent")
                    .font(.headline)
                Text("\(email) at \(receipt.sentAt.formatted(date: .omitted, time: .shortened))")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .padding(8)
                .glassSurface(cornerRadius: 16, tint: Color.green.opacity(0.10))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(cornerRadius: 8)
    }
}
