import SwiftUI

struct DailyZodiacEnergyView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(DailyZodiacService.self) private var zodiacService
    @Environment(MadarNavigationRouter.self) private var router

    @State private var storyImageURL: URL?

    private var palette: MadarPalette { themeManager.palette }
    private var guide: DailyZodiacGuide { zodiacService.currentGuide }
    private var selectedSign: MadarZodiacSign { zodiacService.selectedSign }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            signPickerRibbon
            heroEnergyCard
            metricsRowCard
            sectionsBreakdownCard
            goldenTipAndChecklistCard
            articlesLinkBanner
            culturalDisclaimerFooter
        }
    }

    // MARK: - 1. 12-Sign Horizontal Selector Ribbon
    private var signPickerRibbon: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("برجك اليومي وطاقة اليوم")
                        .font(.headline.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("اختر برجك لتحديث الويدجت تلقائياً • \(zodiacService.activeDateArabic)")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }

                Spacer()

                Button {
                    Task { await zodiacService.refresh() }
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    Circle()
                        .fill(palette.surface)
                        .frame(width: 36, height: 36)
                        .overlay(Circle().strokeBorder(palette.border, lineWidth: 1))
                        .overlay {
                            if zodiacService.isRefreshing {
                                ProgressView().scaleEffect(0.75)
                            } else {
                                Image(systemName: "arrow.clockwise")
                                    .font(.caption.bold())
                                    .foregroundStyle(palette.accentGold)
                            }
                        }
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MadarZodiacSign.allCases) { sign in
                        let isSelected = sign == selectedSign
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                zodiacService.selectSign(sign)
                            }
                            storyImageURL = nil
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            HStack(spacing: 6) {
                                Text(sign.symbol)
                                    .font(.subheadline)
                                Text(sign.nameAr)
                                    .font(.caption.bold())
                            }
                            .padding(.horizontal, 13)
                            .padding(.vertical, 9)
                            .background(
                                Capsule().fill(isSelected ? palette.accentGold : palette.surface)
                            )
                            .overlay(
                                Capsule().strokeBorder(isSelected ? palette.accentGold : palette.border, lineWidth: 1)
                            )
                            .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - 2. Sculptural Nordic-Teal Hero Card
    private var heroEnergyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.16))
                        .frame(width: 56, height: 56)
                    Text(selectedSign.symbol)
                        .font(.system(size: 28))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(guide.displayFullName)
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text("• \(selectedSign.elementAr)")
                            .font(.caption.bold())
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.white.opacity(0.18)))
                            .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                    }
                    Text(selectedSign.dateRangeAr)
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.78))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(guide.energyScore)%")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                    Text("طاقة اليوم")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.80))
                }
            }

            Text(guide.headlineAr)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .lineSpacing(4)

            Text(guide.summaryAr)
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.88))
                .lineSpacing(6)

            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Image(systemName: "sparkles")
                        .font(.caption2)
                    Text("التناغم: \(guide.displayBestMatch)")
                        .font(.caption2.bold())
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(0.15)))
                .foregroundStyle(.white)

                HStack(spacing: 5) {
                    Image(systemName: "paintpalette.fill")
                        .font(.caption2)
                    Text("اللون: \(guide.luckyColor)")
                        .font(.caption2.bold())
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(0.15)))
                .foregroundStyle(.white)

                Spacer()
            }

            HStack(spacing: 10) {
                Button {
                    storyImageURL = renderDailyStoryCard()
                    CoreHapticsEngine.shared.playSuccessTap()
                } label: {
                    Label("تجهيز بطاقة ستوري", systemImage: "square.and.arrow.up")
                        .font(.caption.bold())
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Color.white))
                        .foregroundStyle(Color(red: 0.031, green: 0.184, blue: 0.231))
                }
                .buttonStyle(.plain)

                if let storyImageURL {
                    ShareLink(item: storyImageURL) {
                        Label("مشاركة الآن", systemImage: "paperplane.fill")
                            .font(.caption.bold())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(Color(red: 0.62, green: 0.90, blue: 0.94)))
                            .foregroundStyle(Color(red: 0.031, green: 0.184, blue: 0.231))
                    }
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(palette.heroGradient)
                .shadow(color: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.22), radius: 16, x: 0, y: 8)
        )
    }

    // MARK: - 3. Energy / Focus / Calm Gauges
    private var metricsRowCard: some View {
        HStack(spacing: 10) {
            metricBox(title: "الطاقة", value: guide.energyScore, icon: "bolt.fill")
            metricBox(title: "التركيز", value: guide.focusScore, icon: "scope")
            metricBox(title: "الهدوء", value: guide.calmScore, icon: "moon.stars.fill")
        }
    }

    private func metricBox(title: String, value: Int, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(palette.textSecondary)
                Spacer()
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(palette.accentBlue)
            }
            Text("\(value)%")
                .font(.title3.bold().monospacedDigit())
                .foregroundStyle(palette.textPrimary)
            ProgressView(value: Double(min(max(value, 0), 100)), total: 100)
                .tint(palette.accentGold)
        }
        .padding(13)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(palette.surface))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
    }

    // MARK: - 4. 4-Aspect Daily Reading (Work, Relationships, Finance, Wellness)
    private var sectionsBreakdownCard: some View {
        VStack(spacing: 12) {
            aspectCard(title: "العمل والتركيز", icon: "briefcase.fill", bodyText: guide.workAdviceAr)
            aspectCard(title: "العاطفة والتواصل", icon: "heart.fill", bodyText: guide.relationshipAdviceAr)
            aspectCard(title: "المال والتنظيم", icon: "creditcard.fill", bodyText: guide.financeAdviceAr)
            aspectCard(title: "الصحة والهدوء النفسي", icon: "figure.mind.and.body", bodyText: guide.wellnessAdviceAr)
        }
    }

    private func aspectCard(title: String, icon: String, bodyText: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
                .foregroundStyle(palette.accentBlue)
            Text(bodyText)
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)
                .lineSpacing(6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .madarCard(palette, cornerRadius: 20)
    }

    // MARK: - 5. Golden Tip & Action Checklist
    private var goldenTipAndChecklistCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("النصيحة الذهبية لـ \(guide.displayFullName)", systemImage: "lightbulb.fill")
                .font(.subheadline.bold())
                .foregroundStyle(palette.accentGold)

            Text(guide.goldenTipAr)
                .font(.body.weight(.semibold))
                .foregroundStyle(palette.textPrimary)
                .lineSpacing(5)

            if !guide.actionChecklist.isEmpty {
                Divider()
                Text("خطوات عملية مقترحة لليوم:")
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentBlue)
                ForEach(Array(guide.actionChecklist.enumerated()), id: \.offset) { _, step in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(palette.successGreen)
                            .padding(.top, 3)
                        Text(step)
                            .font(.caption)
                            .foregroundStyle(palette.textPrimary)
                            .lineSpacing(4)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(palette.mintSurface))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
    }

    // MARK: - 6. Jump to Daily Zodiac Articles in Madar Magazine
    private var articlesLinkBanner: some View {
        Button {
            router.openMore(0)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(palette.mintSurface)
                        .frame(width: 44, height: 44)
                    Image(systemName: "book.pages.fill")
                        .font(.title3)
                        .foregroundStyle(palette.accentGold)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("مقالات الأبراج اليومية في مجلة مدار")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("اقرأ المقالات اليومية المفصّلة لجميع الأبراج الـ 12 بتحديث تلقائي يومي")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
                Spacer()
                MadarCircularArrowBadge(
                    background: palette.mintSurface,
                    foreground: palette.accentGold,
                    size: 32
                )
            }
            .madarCard(palette, cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }

    private var culturalDisclaimerFooter: some View {
        Text("ملاحظة: دليل «برجك اليومي وطاقة اليوم» محتوى ثقافي للتأمل اليومي وتنظيم الطاقة والترفيه الإيجابي، ولا يتضمن أي تنبؤات غيبية.")
            .font(.caption2)
            .foregroundStyle(palette.textSecondary)
            .frame(maxWidth: .infinity, alignment: .center)
            .multilineTextAlignment(.center)
            .padding(.top, 2)
    }

    @MainActor
    private func renderDailyStoryCard() -> URL? {
        let card = ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.031, green: 0.184, blue: 0.231),
                    Color(red: 0.075, green: 0.388, blue: 0.459)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            VStack(spacing: 38) {
                Text("مدار • برجك اليومي وطاقة اليوم")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))

                Text(selectedSign.symbol)
                    .font(.system(size: 130))
                    .foregroundStyle(.white)

                Text(guide.displayFullName)
                    .font(.system(size: 62, weight: .bold))
                    .foregroundStyle(.white)

                Text(guide.headlineAr)
                    .font(.system(size: 42, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color(red: 0.78, green: 0.95, blue: 0.98))
                    .padding(.horizontal, 68)

                Text(guide.goldenTipAr)
                    .font(.system(size: 36, weight: .medium))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 74)

                Text("الطاقة \(guide.energyScore)%  •  التركيز \(guide.focusScore)%  •  الهدوء \(guide.calmScore)%")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))

                Text(zodiacService.activeDateArabic)
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .frame(width: 1080, height: 1920)
        .environment(\.layoutDirection, .rightToLeft)

        let renderer = ImageRenderer(content: card)
        renderer.scale = 1.0
        guard let image = renderer.uiImage, let data = image.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Madar-Zodiac-\(selectedSign.rawValue).png")
        try? data.write(to: url, options: .atomic)
        return url
    }
}
