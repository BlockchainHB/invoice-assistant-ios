import Foundation
import UIKit

struct InvoicePDFRenderer: PDFRenderServing {
    func render(draft: InvoiceDraft, profile: ProfileDefaults) throws -> Data {
        let pageSize = CGSize(width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))

        return renderer.pdfData { context in
            context.beginPage()

            let margin: CGFloat = 48
            var y: CGFloat = 56

            draw(profile.businessName, at: CGPoint(x: margin, y: y), size: 24, weight: .bold)
            draw("Invoice", at: CGPoint(x: 460, y: y + 2), size: 22, weight: .semibold)
            y += 44

            draw("From", at: CGPoint(x: margin, y: y), size: 11, weight: .semibold, color: .secondaryLabel)
            draw(profile.senderName, at: CGPoint(x: margin, y: y + 18), size: 14)
            draw(profile.senderEmail, at: CGPoint(x: margin, y: y + 38), size: 14)

            draw("Bill To", at: CGPoint(x: 340, y: y), size: 11, weight: .semibold, color: .secondaryLabel)
            draw(draft.recipientName ?? "Client", at: CGPoint(x: 340, y: y + 18), size: 14)
            draw(draft.recipientEmail, at: CGPoint(x: 340, y: y + 38), size: 14)
            y += 92

            draw("Due \(draft.dueDate.formatted(date: .abbreviated, time: .omitted))", at: CGPoint(x: margin, y: y), size: 13, weight: .semibold)
            if let match = draft.calendarMatch {
                draw(match.title, at: CGPoint(x: margin, y: y + 22), size: 13, color: .secondaryLabel)
            }
            y += 64

            drawRule(y: y)
            y += 18
            draw("Description", at: CGPoint(x: margin, y: y), size: 12, weight: .semibold, color: .secondaryLabel)
            draw("Amount", at: CGPoint(x: 480, y: y), size: 12, weight: .semibold, color: .secondaryLabel)
            y += 28

            for charge in draft.chargeDetails {
                draw(charge.description, at: CGPoint(x: margin, y: y), size: 14)
                draw(currency(charge.amountCents), at: CGPoint(x: 480, y: y), size: 14)
                y += 30
            }

            y += 12
            drawRule(y: y)
            y += 22
            draw("Total", at: CGPoint(x: 390, y: y), size: 16, weight: .semibold)
            draw(currency(draft.totalCents), at: CGPoint(x: 480, y: y), size: 16, weight: .bold)
            y += 58

            draw("Payment Instructions", at: CGPoint(x: margin, y: y), size: 13, weight: .semibold)
            drawWrapped(draft.paymentInstructions, in: CGRect(x: margin, y: y + 22, width: pageSize.width - margin * 2, height: 100), size: 13)
        }
    }

    private func draw(_ text: String, at point: CGPoint, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = .label) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: size, weight: weight),
            .foregroundColor: color
        ]
        text.draw(at: point, withAttributes: attributes)
    }

    private func drawWrapped(_ text: String, in rect: CGRect, size: CGFloat) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 4
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: size),
            .foregroundColor: UIColor.label,
            .paragraphStyle: paragraph
        ]
        text.draw(in: rect, withAttributes: attributes)
    }

    private func drawRule(y: CGFloat) {
        UIColor.separator.setStroke()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 48, y: y))
        path.addLine(to: CGPoint(x: 564, y: y))
        path.lineWidth = 1
        path.stroke()
    }

    private func currency(_ cents: Int) -> String {
        (Double(cents) / 100).formatted(.currency(code: "CAD"))
    }
}
