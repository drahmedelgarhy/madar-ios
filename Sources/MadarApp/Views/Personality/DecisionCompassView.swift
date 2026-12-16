import SwiftUI

struct DecisionCompassView: View {
    @Environment(ThemeManager.self) private var themeManager

    @State private var decisionTitle = ""
    @State private var clarityScore: Double = 7
    @State private var longTermImpact: Double = 8
    @State private var valuesAlignment: Double = 8
    @State private var timeEffortRatio: Double = 6

    private var palette: MadarPalette { themeManager.palette }

    private var totalScore: Int {
        Int(((clarityScore + longTermImpact + valuesAlignment + timeEffortRatio) / 40.0) * 100.0)
    }

    private var recommendationText: String {
        if totalScore >= 78 {
            return "قرار قوي ومتوازن: يتمتع بوضوح عالٍ وأثر إيجابي يستحق المضي فيه بخطة عملية."
        } else if totalScore >= 55 {
            return "قرار يحتاج تحسيناً بسيطاً: حدّد خطوة تجريبية صغيرة قبل الالتزام الكامل لتقليل المخاطرة."
        } else {
            return "يُنصح بالتريث والمراجعة: أعد تقييم التوقيت أو ابحث عن بديل أقل استنزافاً للطاقة والوقت."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("بوصلة القرار الموضوعية", systemImage: "safari.fill")
                .font(.headline)
                .foregroundStyle(palette.accentGold)
            Text("قيّم أي قرار مهني أو شخصي عبر 4 معايير واضحة بعيداً عن التردد أو الاندفاع.")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            TextField("اكتب القرار الذي تفكر فيه...", text: $decisionTitle)
                .textFieldStyle(.plain)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
                .foregroundStyle(palette.textPrimary)

            axisSlider(title: "وضوح المعطيات والمعلومات", value: $clarityScore)
            axisSlider(title: "الأثر الإيجابي بعد 6 أشهر", value: $longTermImpact)
            axisSlider(title: "التوافق مع أولوياتك وقيمك", value: $valuesAlignment)
            axisSlider(title: "تناسب الوقت والجهد المطلوب", value: $timeEffortRatio)

            Divider().overlay(palette.border)

            HStack {
                Text("مؤشر جاهزية القرار")
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text("\(totalScore)%")
                    .font(.title2.bold().monospacedDigit())
                    .foregroundStyle(palette.accentGold)
            }

            Text(recommendationText)
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
        }
        .madarCard(palette)
    }

    private func axisSlider(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                Spacer()
                Text("\(Int(value.wrappedValue))/10")
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentGold)
            }
            Slider(value: value, in: 1...10, step: 1)
                .tint(palette.accentGold)
        }
    }
}
