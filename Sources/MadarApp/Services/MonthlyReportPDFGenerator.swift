import Foundation
import UIKit

enum MonthlyReportPDFGenerator {
    static func generatePDF(
        moods: [MoodEntry],
        journalEntries: [JournalEntry],
        habits: [HabitItem],
        personalityCode: String?
    ) -> URL? {
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let avgEnergy = moods.isEmpty ? 0 : Int(moods.map(\.energyPercent).reduce(0, +) / moods.count)
        let avgMood = moods.isEmpty ? 0.0 : Double(moods.map(\.moodScore).reduce(0, +)) / Double(moods.count)

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .right

            let headerAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                .foregroundColor: UIColor(red: 0.05, green: 0.13, blue: 0.28, alpha: 1.0),
                .paragraphStyle: paragraphStyle
            ]
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .medium),
                .foregroundColor: UIColor.darkGray,
                .paragraphStyle: paragraphStyle
            ]
            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 13, weight: .regular),
                .foregroundColor: UIColor.black,
                .paragraphStyle: paragraphStyle
            ]

            let title = "تقرير التوازن والإنجاز الشهري — تطبيق مدار"
            title.draw(in: CGRect(x: 40, y: 44, width: 515, height: 34), withAttributes: headerAttrs)

            let dateText = "تاريخ الإصدار: " + Date().formatted(date: .long, time: .omitted)
            dateText.draw(in: CGRect(x: 40, y: 82, width: 515, height: 24), withAttributes: subAttrs)

            let summary = """
            ملخص الأداء والمزاج:
            • عدد تسجيلات المزاج: \(moods.count)
            • متوسط الطاقة اليومية: \(avgEnergy)%
            • متوسط جودة المزاج: \(String(format: "%.1f", avgMood)) من 5
            • عدد تدوينات المفكرة: \(journalEntries.count)
            • نمط الشخصية المسجّل: \(personalityCode ?? "لم يُحدد بعد")

            أعلى العادات التزاماً:
            \(habits.prefix(5).map { "- \($0.title): سلسلة \($0.streakCount) يوم" }.joined(separator: "\n"))

            أحدث تدوينات المفكرة:
            \(journalEntries.prefix(4).map { "• [\($0.createdAt.formatted(date: .abbreviated, time: .omitted))] \($0.bodyText.prefix(120))" }.joined(separator: "\n\n"))
            """

            summary.draw(in: CGRect(x: 40, y: 126, width: 515, height: 650), withAttributes: bodyAttrs)

            let footer = "Madar Daily Focus & Mood — تقرير شخصي محفوظ على جهازك."
            footer.draw(in: CGRect(x: 40, y: 790, width: 515, height: 22), withAttributes: subAttrs)
        }

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Madar-Monthly-Report.pdf")
        do {
            try data.write(to: tempURL, options: .atomic)
            return tempURL
        } catch {
            return nil
        }
    }
}
