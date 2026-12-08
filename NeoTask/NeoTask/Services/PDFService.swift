import Foundation
import PDFKit
import UIKit

struct PDFService {
    /// Renders a list of tasks to a PDF and returns the data.
    static func generate(tasks: [Task], title: String = "My Tasks") -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            ctx.beginPage()

            let bgColor = UIColor(red: 0.91, green: 0.91, blue: 0.93, alpha: 1)
            bgColor.setFill()
            UIRectFill(pageRect)

            // Title
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .bold),
                .foregroundColor: UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1)
            ]
            let titleStr = NSAttributedString(string: title, attributes: titleAttr)
            titleStr.draw(at: CGPoint(x: 40, y: 40))

            let dateAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11, weight: .regular),
                .foregroundColor: UIColor.gray
            ]
            let dateStr = NSAttributedString(
                string: "Generated \(Date().formatted(date: .long, time: .shortened))",
                attributes: dateAttr
            )
            dateStr.draw(at: CGPoint(x: 40, y: 72))

            // Divider
            let dividerPath = UIBezierPath()
            dividerPath.move(to: CGPoint(x: 40, y: 90))
            dividerPath.addLine(to: CGPoint(x: pageRect.width - 40, y: 90))
            UIColor.gray.withAlphaComponent(0.3).setStroke()
            dividerPath.stroke()

            var yOffset: CGFloat = 108
            let cardH: CGFloat = 64
            let cardPad: CGFloat = 12

            let bodyAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1)
            ]
            let subAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor.gray
            ]

            for task in tasks {
                if yOffset + cardH > pageRect.height - 40 {
                    ctx.beginPage()
                    bgColor.setFill()
                    UIRectFill(pageRect)
                    yOffset = 40
                }

                // Card background
                let cardRect = CGRect(x: 32, y: yOffset, width: pageRect.width - 64, height: cardH)
                let cardPath = UIBezierPath(roundedRect: cardRect, cornerRadius: 12)
                UIColor.white.withAlphaComponent(0.6).setFill()
                cardPath.fill()

                // Priority indicator
                let indicatorRect = CGRect(x: 32, y: yOffset, width: 4, height: cardH)
                let indicatorPath = UIBezierPath(roundedRect: indicatorRect, cornerRadius: 2)
                priorityColor(task.priority).setFill()
                indicatorPath.fill()

                // Title
                let titleText = task.isCompleted ? "✓ \(task.title)" : task.title
                NSAttributedString(string: titleText, attributes: bodyAttr)
                    .draw(at: CGPoint(x: 44, y: yOffset + cardPad))

                // Subtitle
                var sub = task.priority.rawValue
                if let date = task.dueDate {
                    sub += " · Due \(date.formatted(date: .abbreviated, time: .omitted))"
                }
                NSAttributedString(string: sub, attributes: subAttr)
                    .draw(at: CGPoint(x: 44, y: yOffset + cardPad + 20))

                if !task.notes.isEmpty {
                    NSAttributedString(string: task.notes, attributes: subAttr)
                        .draw(in: CGRect(x: 44, y: yOffset + cardPad + 36,
                                         width: cardRect.width - 24, height: 16))
                }

                yOffset += cardH + 8
            }
        }
    }

    private static func priorityColor(_ priority: Priority) -> UIColor {
        switch priority {
        case .high:   return UIColor(red: 1.0, green: 0.45, blue: 0.45, alpha: 1)
        case .medium: return UIColor(red: 1.0, green: 0.75, blue: 0.3,  alpha: 1)
        case .low:    return UIColor(red: 0.4, green: 0.8,  blue: 0.6,  alpha: 1)
        }
    }
}
