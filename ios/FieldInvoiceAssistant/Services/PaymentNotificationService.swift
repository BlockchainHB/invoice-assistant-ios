import Foundation
import UserNotifications

struct PaymentNotificationService {
    func schedulePaymentReceived(for notice: PaymentNotice) async {
        guard await requestAuthorization() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Payment received"
        content.body = "\(currency(notice.amountCents)) from \(notice.recipientEmail)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "payment-\(notice.id.uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        )

        try? await UNUserNotificationCenter.current().add(request)
    }

    private func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    private func currency(_ cents: Int) -> String {
        (Double(cents) / 100).formatted(.currency(code: "CAD"))
    }
}

final class PaymentNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
