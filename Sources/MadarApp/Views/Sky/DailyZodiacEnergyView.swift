import SwiftUI

enum ZodiacStoryTheme: String, CaseIterable, Identifiable {
    case elementAuto = "لون البرج"
    case royalGold = "ملكي ذهبي"
    case nordicTeal = "بترولي فاخر"
    case cosmicViolet = "سديم ليلي"

    var id: String { rawValue }

    func gradientColors(for sign: MadarZodiacSign) -> [Color] {
        switch self {
        case .elementAuto:
            switch sign {
            case .aries, .leo, .sagittarius:
                return [Color(red: 0.24, green: 0.05, blue: 0.11), Color(red: 0.56, green: 0.22, blue: 0.08), Color(red: 0.12, green: 0.04, blue: 0.09)]
            case .taurus, .virgo, .capricorn:
                return [Color(red: 0.04, green: 0.19, blue: 0.16), Color(red: 0.10, green: 0.36, blue: 0.28), Color(red: 0.03, green: 0.12, blue: 0.11)]
            case .gemini, .libra, .aquarius:
                return [Color(red: 0.04, green: 0.10, blue: 0.28), Color(red: 0.09, green: 0.29, blue: 0.56), Color(red: 0.03, green: 0.08, blue: 0.20)]
            case .cancer, .scorpio, .pisces:
                return [Color(red: 0.05, green: 0.16, blue: 0.27), Color(red: 0.16, green: 0.14, blue: 0.42), Color(red: 0.04, green: 0.09, blue: 0.20)]
            }
        case .royalGold:
            return [Color(red: 0.05, green: 0.09, blue: 0.22), Color(red: 0.12, green: 0.22, blue: 0.46), Color(red: 0.04, green: 0.07, blue: 0.16)]
        case .nordicTeal:
            return [Color(red: 0.031, green: 0.184, blue: 0.231), Color(red: 0.075, green: 0.388, blue: 0.459), Color(red: 0.024, green: 0.125, blue: 0.165)]
        case .cosmicViolet:
            return [Color(red: 0.13, green: 0.06, blue: 0.26), Color(red: 0.30, green: 0.12, blue: 0.44), Color(red: 0.07, green: 0.04, blue: 0.18)]
        }
    }

    var accentColor: Color {
        switch self {
        case .elementAuto: return Color(red: 0.96, green: 0.82, blue: 0.48)
        case .royalGold: return Color(red: 0.98, green: 0.84, blue: 0.46)
        case .nordicTeal: return Color(red: 0.65, green: 0.92, blue: 0.95)
        case .cosmicViolet: return Color(red: 0.95, green: 0.78, blue: 0.98)
        }
    }
}

struct DailyZodiacEnergyView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(DailyZodiacService.self) private var zodiacService
    @Environment(MadarNavigationRouter.self) private var router

    @State private var selectedStoryTheme: ZodiacStoryTheme = .elementAuto
    @State private var showStoryStudio = false

    private var palette: MadarPalette { themeManager.palette }
    private var guide: DailyZodiacGuide { zodiacService.currentGuide }
    private var selectedSign: MadarZodiacSign { zodiacService.selectedSign }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            signPickerRibbon
            heroEnergyCard
            comprehensiveMetersGrid
            compatibilityAndHighlightsCard
            sectionsBreakdownCard
            MadarNativeAdCard()
            goldenTipAndChecklistCard
            storyShareBannerCard
            articlesLinkBanner
            culturalDisclaimerFooter
        }
        .sheet(isPresented: $showStoryStudio) {
            DailyZodiacStoryStudioSheet(
                sign: selectedSign,
                guide: guide,
                dateArabic: zodiacService.activeDateArabic,
                selectedTheme: $selectedStoryTheme
            )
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
                    Text("يتجدد يومياً تلقائياً مع الويدجت • \(zodiacService.activeDateArabic)")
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

    // MARK: - 2. Sculptural Hero Card
    private var heroEnergyCard: some View {
        let colors = ZodiacStoryTheme.elementAuto.gradientColors(for: selectedSign)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.16))
                        .frame(width: 58, height: 58)
                        .overlay(Circle().strokeBorder(Color(red: 0.96, green: 0.82, blue: 0.48).opacity(0.6), lineWidth: 1.5))
                    Text(selectedSign.symbol)
                        .font(.system(size: 30))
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
                            .foregroundStyle(Color(red: 0.96, green: 0.82, blue: 0.48))
                    }
                    Text(selectedSign.dateRangeAr)
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.80))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(guide.energyScore)%")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(Color(red: 0.96, green: 0.82, blue: 0.48))
                    Text("طاقة اليوم")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.82))
                }
            }

            Text(guide.headlineAr)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .lineSpacing(4)

            Text(guide.summaryAr)
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.90))
                .lineSpacing(6)

            Button {
                showStoryStudio = true
                CoreHapticsEngine.shared.playLightTap()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.rectangle.stack.fill")
                    Text("تصميم ومشاركة بطاقة \(guide.displayFullName) الاحترافية")
                        .font(.caption.bold())
                    Spacer()
                    Image(systemName: "square.and.arrow.up")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(Capsule().fill(Color.white))
                .foregroundStyle(Color(red: 0.031, green: 0.184, blue: 0.231))
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(LinearGradient(colors: colors, startPoint: .topTrailing, endPoint: .bottomLeading))
                .shadow(color: Color.black.opacity(0.22), radius: 16, x: 0, y: 8)
        )
    }

    // MARK: - 3. Comprehensive 4-Pillar Meters (Career, Love, Friendship, Health)
    private var comprehensiveMetersGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            metricBox(title: "المهنة والعمل", value: guide.focusScore, icon: "briefcase.fill")
            metricBox(title: "الحب والعاطفة", value: guide.resolvedLoveScore, icon: "heart.fill")
            metricBox(title: "الصداقة والتواصل", value: guide.resolvedFriendshipScore, icon: "person.2.fill")
            metricBox(title: "الصحة والهدوء", value: guide.resolvedHealthScore, icon: "figure.mind.and.body")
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

    // MARK: - 4. Love Match, Friendship Match, Golden Hour, Color & Number
    private var compatibilityAndHighlightsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("مؤشرات وتوافقات اليوم المميزة", systemImage: "sparkles")
                .font(.subheadline.bold())
                .foregroundStyle(palette.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                highlightPill(icon: "heart.circle.fill", label: "التوافق في الحب", value: guide.displayBestMatch)
                highlightPill(icon: "person.2.circle.fill", label: "التوافق في الصداقة", value: guide.displayFriendshipMatch)
                highlightPill(icon: "paintpalette.fill", label: "اللون المميز", value: guide.luckyColor)
                highlightPill(icon: "clock.fill", label: "الساعة الذهبية", value: guide.resolvedGoldenHour)
            }
        }
        .madarCard(palette, cornerRadius: 22)
    }

    private func highlightPill(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(palette.accentGold)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(palette.textSecondary)
                Text(value)
                    .font(.caption.bold())
                    .foregroundStyle(palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.mintSurface))
    }

    // MARK: - 5. 5-Aspect Daily Reading (Career, Love, Friendship, Health, Finance)
    private var sectionsBreakdownCard: some View {
        VStack(spacing: 12) {
            aspectCard(title: "مهنياً والتركيز (\(guide.focusScore)%)", icon: "briefcase.fill", bodyText: guide.workAdviceAr)
            aspectCard(title: "عاطفياً والحب (\(guide.resolvedLoveScore)%)", icon: "heart.fill", bodyText: guide.relationshipAdviceAr)
            aspectCard(title: "الصداقة والعلاقات (\(guide.resolvedFriendshipScore)%)", icon: "person.2.fill", bodyText: guide.displayFriendshipAdvice)
            aspectCard(title: "صحياً والهدوء النفسي (\(guide.resolvedHealthScore)%)", icon: "figure.mind.and.body", bodyText: guide.wellnessAdviceAr)
            aspectCard(title: "مالياً والتنظيم (\(guide.resolvedFinanceScore)%)", icon: "creditcard.fill", bodyText: guide.financeAdviceAr)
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

    // MARK: - 6. Golden Tip & Checklist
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

    // MARK: - 7. Luxury Story Card Banner
    private var storyShareBannerCard: some View {
        Button {
            showStoryStudio = true
            CoreHapticsEngine.shared.playLightTap()
        } label: {
            HStack(spacing: 12) {
                Image("MadarBrandMark")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text("استوديو بطاقة المشاركة الفاخرة (4 ألوان)")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("بطاقة ستوري بتصميم احترافي بشعار مدار و abrag.net")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
                Spacer()
                MadarCircularArrowBadge(background: palette.mintSurface, foreground: palette.accentGold, size: 32)
            }
            .madarCard(palette, cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 8. Jump to Daily Zodiac Articles in Madar Magazine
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
                MadarCircularArrowBadge(background: palette.mintSurface, foreground: palette.accentGold, size: 32)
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
}

// MARK: - Ultra-Luxury 1080x1920 Story Card Studio Sheet
private struct DailyZodiacStoryStudioSheet: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let sign: MadarZodiacSign
    let guide: DailyZodiacGuide
    let dateArabic: String
    @Binding var selectedTheme: ZodiacStoryTheme

    @State private var renderedURL: URL?

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Color Theme Picker Pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(ZodiacStoryTheme.allCases) { theme in
                                    let isSelected = theme == selectedTheme
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedTheme = theme
                                        }
                                        renderedURL = renderHighResPoster()
                                        CoreHapticsEngine.shared.playLightTap()
                                    } label: {
                                        HStack(spacing: 6) {
                                            Circle()
                                                .fill(LinearGradient(colors: theme.gradientColors(for: sign), startPoint: .topLeading, endPoint: .bottomTrailing))
                                                .frame(width: 14, height: 14)
                                                .overlay(Circle().stroke(theme.accentColor, lineWidth: 1))
                                            Text(theme.rawValue)
                                                .font(.caption.bold())
                                        }
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(isSelected ? palette.accentGold : palette.surface))
                                        .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }

                        // Live Scaled Preview of the Luxury Story Poster
                        ZodiacLuxuryStoryPosterView(
                            sign: sign,
                            guide: guide,
                            dateArabic: dateArabic,
                            theme: selectedTheme,
                            scale: 0.30
                        )
                        .frame(width: 1080 * 0.30, height: 1920 * 0.30)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .shadow(color: Color.black.opacity(0.28), radius: 22, x: 0, y: 12)

                        // Share CTA
                        if let renderedURL {
                            ShareLink(
                                item: renderedURL,
                                preview: SharePreview("\(guide.displayFullName) • طاقة اليوم", image: Image(uiImage: UIImage(contentsOfFile: renderedURL.path) ?? UIImage()))
                            ) {
                                Label("مشاركة البطاقة بدقة فائقة (إنستغرام · واتساب · سناب)", systemImage: "square.and.arrow.up.fill")
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .background(Capsule().fill(palette.accentGold))
                                    .foregroundStyle(palette.onAccent)
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 14)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .navigationTitle("بطاقة المشاركة الاحترافية")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
            .onAppear {
                renderedURL = renderHighResPoster()
            }
        }
    }

    @MainActor
    private func renderHighResPoster() -> URL? {
        let poster = ZodiacLuxuryStoryPosterView(
            sign: sign,
            guide: guide,
            dateArabic: dateArabic,
            theme: selectedTheme,
            scale: 1.0
        )
        .frame(width: 1080, height: 1920)
        .environment(\.layoutDirection, .rightToLeft)

        let renderer = ImageRenderer(content: poster)
        renderer.scale = 1.0
        guard let image = renderer.uiImage, let data = image.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Madar-\(sign.rawValue)-\(selectedTheme.rawValue).png")
        try? data.write(to: url, options: .atomic)
        return url
    }
}

private struct ZodiacLuxuryStoryPosterView: View {
    let sign: MadarZodiacSign
    let guide: DailyZodiacGuide
    let dateArabic: String
    let theme: ZodiacStoryTheme
    let scale: CGFloat

    private func s(_ v: CGFloat) -> CGFloat { v * scale }

    var body: some View {
        let colors = theme.gradientColors(for: sign)
        let accent = theme.accentColor

        ZStack {
            LinearGradient(colors: colors, startPoint: .topTrailing, endPoint: .bottomLeading)

            // Ambient glowing cosmic orbs & fine orbital rings
            Circle()
                .fill(RadialGradient(colors: [accent.opacity(0.28), .clear], center: .center, startRadius: s(10), endRadius: s(420)))
                .frame(width: s(840), height: s(840))
                .offset(x: s(220), y: s(-560))

            Circle()
                .fill(RadialGradient(colors: [Color.white.opacity(0.14), .clear], center: .center, startRadius: s(10), endRadius: s(380)))
                .frame(width: s(760), height: s(760))
                .offset(x: s(-260), y: s(520))

            Circle()
                .stroke(accent.opacity(0.20), lineWidth: s(2))
                .frame(width: s(860), height: s(860))
                .offset(y: s(-180))

            Circle()
                .stroke(Color.white.opacity(0.10), style: StrokeStyle(lineWidth: s(1.5), dash: [s(10), s(10)]))
                .frame(width: s(640), height: s(640))
                .offset(y: s(-180))

            // Outer museum-grade gold hairline frame
            RoundedRectangle(cornerRadius: s(52), style: .continuous)
                .stroke(
                    LinearGradient(colors: [accent.opacity(0.65), Color.white.opacity(0.15), accent.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: s(3)
                )
                .padding(s(42))

            VStack(spacing: s(34)) {
                // Top Brand Pill with real Madar App Icon
                HStack(spacing: s(18)) {
                    Image("MadarBrandMark")
                        .resizable()
                        .scaledToFill()
                        .frame(width: s(72), height: s(72))
                        .clipShape(RoundedRectangle(cornerRadius: s(18), style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: s(18), style: .continuous).stroke(accent.opacity(0.7), lineWidth: s(2)))

                    VStack(alignment: .leading, spacing: s(4)) {
                        Text("تطبيق مدار • برجك اليومي وطاقة اليوم")
                            .font(.system(size: s(28), weight: .bold))
                            .foregroundStyle(.white)
                        Text(dateArabic)
                            .font(.system(size: s(24), weight: .medium))
                            .foregroundStyle(accent)
                    }
                    Spacer()
                }
                .padding(.horizontal, s(86))
                .padding(.top, s(96))

                // Glowing Emblem & Sign Title
                VStack(spacing: s(18)) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(0.16))
                            .frame(width: s(210), height: s(210))
                        Circle()
                            .stroke(accent.opacity(0.75), lineWidth: s(4))
                            .frame(width: s(210), height: s(210))
                        Text(sign.symbol)
                            .font(.system(size: s(108)))
                            .foregroundStyle(.white)
                    }

                    Text(guide.displayFullName)
                        .font(.system(size: s(74), weight: .heavy))
                        .foregroundStyle(.white)

                    Text("عنصر \(sign.elementAr)  •  طاقة اليوم \(guide.energyScore)%")
                        .font(.system(size: s(30), weight: .bold))
                        .padding(.horizontal, s(32))
                        .padding(.vertical, s(12))
                        .background(Capsule().fill(Color.white.opacity(0.14)))
                        .overlay(Capsule().stroke(accent.opacity(0.45), lineWidth: s(1.5)))
                        .foregroundStyle(accent)
                }

                // Headline
                Text("«\(guide.headlineAr)»")
                    .font(.system(size: s(42), weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(s(12))
                    .padding(.horizontal, s(90))

                // 4 Glass KPI Pills (Career, Love, Friendship, Health)
                HStack(spacing: s(16)) {
                    posterKpi("المهنة", guide.focusScore, accent)
                    posterKpi("الحب", guide.resolvedLoveScore, accent)
                    posterKpi("الصداقة", guide.resolvedFriendshipScore, accent)
                    posterKpi("الصحة", guide.resolvedHealthScore, accent)
                }
                .padding(.horizontal, s(86))

                // Frosted Glass Summary Card (Golden Tip + Matches + Color)
                VStack(alignment: .leading, spacing: s(20)) {
                    Text("النصيحة الذهبية اليوم")
                        .font(.system(size: s(28), weight: .bold))
                        .foregroundStyle(accent)

                    Text(guide.goldenTipAr)
                        .font(.system(size: s(34), weight: .semibold))
                        .foregroundStyle(.white)
                        .lineSpacing(s(10))

                    Rectangle()
                        .fill(Color.white.opacity(0.16))
                        .frame(height: s(1.5))

                    HStack {
                        VStack(alignment: .leading, spacing: s(6)) {
                            Text("توافق الحب")
                                .font(.system(size: s(22), weight: .medium))
                                .foregroundStyle(.white.opacity(0.74))
                            Text(guide.displayBestMatch)
                                .font(.system(size: s(28), weight: .bold))
                                .foregroundStyle(accent)
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: s(6)) {
                            Text("توافق الصداقة")
                                .font(.system(size: s(22), weight: .medium))
                                .foregroundStyle(.white.opacity(0.74))
                            Text(guide.displayFriendshipMatch)
                                .font(.system(size: s(28), weight: .bold))
                                .foregroundStyle(accent)
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: s(6)) {
                            Text("اللون المميز")
                                .font(.system(size: s(22), weight: .medium))
                                .foregroundStyle(.white.opacity(0.74))
                            Text(guide.luckyColor)
                                .font(.system(size: s(28), weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .padding(s(38))
                .background(
                    RoundedRectangle(cornerRadius: s(36), style: .continuous)
                        .fill(Color.white.opacity(0.11))
                        .overlay(
                            RoundedRectangle(cornerRadius: s(36), style: .continuous)
                                .stroke(Color.white.opacity(0.22), lineWidth: s(2))
                        )
                )
                .padding(.horizontal, s(86))

                Spacer(minLength: 0)

                // Signature Footer with App Logo + abrag.net
                HStack(spacing: s(16)) {
                    Image("MadarBrandMark")
                        .resizable()
                        .scaledToFill()
                        .frame(width: s(52), height: s(52))
                        .clipShape(RoundedRectangle(cornerRadius: s(14), style: .continuous))

                    Text("مدار  •  abrag.net")
                        .font(.system(size: s(32), weight: .heavy))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, s(38))
                .padding(.vertical, s(18))
                .background(Capsule().fill(Color.black.opacity(0.32)))
                .overlay(Capsule().stroke(accent.opacity(0.65), lineWidth: s(2)))
                .padding(.bottom, s(92))
            }
        }
    }

    private func posterKpi(_ title: String, _ score: Int, _ accent: Color) -> some View {
        VStack(spacing: s(8)) {
            Text("\(score)%")
                .font(.system(size: s(40), weight: .heavy))
                .foregroundStyle(.white)
            Text(title)
                .font(.system(size: s(24), weight: .bold))
                .foregroundStyle(accent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, s(22))
        .background(
            RoundedRectangle(cornerRadius: s(26), style: .continuous)
                .fill(Color.white.opacity(0.12))
                .overlay(RoundedRectangle(cornerRadius: s(26), style: .continuous).stroke(Color.white.opacity(0.18), lineWidth: s(1.5)))
        )
    }
}
