import SwiftUI

struct CompatibilityExplorerView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(MadarEncyclopediaStore.self) private var encyclopedia

    @State private var firstSlug: String = ""
    @State private var secondSlug: String = "libra"

    private var palette: MadarPalette { themeManager.palette }

    private var effectiveFirst: String {
        firstSlug.isEmpty ? userProfile.selectedSignSlug : firstSlug
    }

    private var report: CompatibilityPairItem? {
        encyclopedia.compatibility(signA: effectiveFirst, signB: secondSlug)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                Label("موسوعة التوافق والتواصل (144 ثنائياً)", systemImage: "person.2.circle.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Text("اختر نمط شخصيتك ونمط الطرف الآخر (شريك، زميل، أو صديق) لاكتشاف نقاط الانسجام وطرق التواصل الفعّال.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("الطرف الأول")
                            .font(.caption2.bold())
                            .foregroundStyle(palette.textSecondary)
                        Picker("الطرف الأول", selection: Binding(
                            get: { effectiveFirst },
                            set: { firstSlug = $0 }
                        )) {
                            ForEach(MadarEncyclopediaStore.allSignOptions) { opt in
                                Text(opt.nameAr).tag(opt.slug)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(palette.accentGold)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("الطرف الثاني")
                            .font(.caption2.bold())
                            .foregroundStyle(palette.textSecondary)
                        Picker("الطرف الثاني", selection: $secondSlug) {
                            ForEach(MadarEncyclopediaStore.allSignOptions) { opt in
                                Text(opt.nameAr).tag(opt.slug)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(palette.accentGold)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                }
            }
            .madarCard(palette)

            if let report {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(report.signANameAr) × \(report.signBNameAr)")
                                .font(.title3.bold())
                                .foregroundStyle(palette.textPrimary)
                            Text(report.harmonyTitleAr)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentGold)
                        }
                        Spacer()
                        Text("\(report.overallScore)%")
                            .font(.title2.bold().monospacedDigit())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(palette.accentGold))
                            .foregroundStyle(Color.black)
                    }

                    Text(report.summaryAr)
                        .font(.subheadline)
                        .foregroundStyle(palette.textPrimary)
                        .lineSpacing(5)

                    VStack(spacing: 8) {
                        scoreBar("التواصل والحوار", report.communicationScore)
                        scoreBar("الشراكة المهنية", report.workScore)
                        scoreBar("الانسجام العاطفي", report.loveScore)
                        scoreBar("الاستقرار الأسري", report.marriageScore)
                        scoreBar("الصداقة والدعم", report.friendshipScore)
                    }

                    Divider().overlay(palette.border)

                    analysisSection("التفاهم العاطفي", report.loveAnalysisAr)
                    analysisSection("الاستقرار والشراكة", report.marriageAnalysisAr)
                    analysisSection("التعاون في العمل", report.workAnalysisAr)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("أبرز نقاط القوة")
                            .font(.caption.bold())
                            .foregroundStyle(palette.successGreen)
                        ForEach(report.strengthsAr, id: \.self) { point in
                            Text("• \(point)")
                                .font(.caption)
                                .foregroundStyle(palette.textPrimary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("نصيحة ذهبية")
                            .font(.caption.bold())
                            .foregroundStyle(palette.accentGold)
                        Text(report.goldenAdviceAr)
                            .font(.subheadline)
                            .foregroundStyle(palette.textPrimary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                }
                .madarCard(palette)
            }
        }
    }

    private func scoreBar(_ title: String, _ score: Int) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                Spacer()
                Text("\(score)%")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundStyle(palette.accentGold)
            }
            ProgressView(value: Double(score), total: 100.0)
                .tint(palette.accentGold)
        }
    }

    private func analysisSection(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(palette.accentGold)
            Text(body)
                .font(.subheadline)
                .foregroundStyle(palette.textSecondary)
                .lineSpacing(4)
        }
    }
}
