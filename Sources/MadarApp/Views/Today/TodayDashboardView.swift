import Charts
import SwiftData
import SwiftUI
import WidgetKit

struct TodayDashboardView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(SleepSoundMixerEngine.self) private var sleepMixer
    @Environment(CelestialNotificationManager.self) private var notificationManager
    @Environment(MadarArticlesService.self) private var articlesService
    @Environment(RemoteSectionsService.self) private var remoteSections
    @Environment(DailyZodiacService.self) private var zodiacService
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(MadarNavigationRouter.self) private var router
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @Query(sort: \DailyPriority.createdAt, order: .forward) private var allPriorities: [DailyPriority]
    @Query(sort: \HabitItem.sortOrder, order: .forward) private var habits: [HabitItem]

    @State private var selectedMood: MoodOption = .calm
    @State private var energyPercent: Double = 78
    @State private var newPriorityTitle: String = ""
    @State private var showMorningRoutine = false
    @State private var showProfileEditor = false
    @State private var selectedRemoteSection: MadarRemoteSectionCard?
    @State private var storyImageURL: URL?
    @State private var chartRangeDays: Int = 7

    private var palette: MadarPalette { themeManager.palette }
    private var todayKey: String { DailyPriority.dayKeyString(for: Date()) }
    private var todayPriorities: [DailyPriority] {
        allPriorities.filter { $0.dayKey == todayKey }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        swissHeaderSection
                        moonSkyHeroCard
                        balanceOverviewCard
                        quickAccessSection
                        dailyZodiacHighlightCard
                        featuredArticleStripCard
                        dynamicRemoteSectionsSection
                        MadarNativeAdCard()
                        widgetsSiriStripCard
                        morningRoutineBanner
                        moodCheckInCard
                        prioritiesCard
                        habitsCard
                        moodChartCard
                        affirmationStoryCard
                        MadarBannerAdCard()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 26)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showMorningRoutine) {
                MorningRoutineSheet { mood, energy, priorities in
                    saveMoodEntry(mood: mood, energy: energy)
                    for title in priorities where !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        modelContext.insert(DailyPriority(title: title))
                    }
                    syncWidgetSnapshot()
                }
            }
            .sheet(isPresented: $showProfileEditor) {
                OnboardingFlowView()
            }
            .sheet(item: $selectedRemoteSection) { section in
                MadarRemoteSectionDetailSheet(section: section) {
                    if let mix = section.soundMixVolumes, !mix.isEmpty {
                        _ = sleepMixer.applyMix(mix, isPro: subscriptionManager.isPro)
                        selectedRemoteSection = nil
                        router.openFocus(.sleep)
                    }
                }
            }
            .onAppear {
                if let latest = moods.first {
                    energyPercent = Double(latest.energyPercent)
                    if let opt = MoodOption(rawValue: latest.moodScore) {
                        selectedMood = opt
                    }
                }
                zodiacService.syncSignFromBirthDateIfUnset(userProfile.birthDate)
                syncWidgetSnapshot()
            }
        }
    }

    // MARK: - 1. Swiss Clean Editorial Header
    private var swissHeaderSection: some View {
        HStack(spacing: 12) {
            Button {
                showProfileEditor = true
                CoreHapticsEngine.shared.playLightTap()
            } label: {
                HStack(spacing: 11) {
                    ZStack {
                        Circle()
                            .fill(palette.heroGradient)
                            .frame(width: 44, height: 44)
                        Text(userInitial)
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(greetingSubtitle)
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                        Text(displayHeadlineName)
                            .font(.title3.bold())
                            .foregroundStyle(palette.textPrimary)
                            .lineLimit(1)
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(palette.accentBlue)
                    Text("\(maxStreak)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(palette.textPrimary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Capsule().fill(palette.surface))
                .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))

                Button {
                    router.openMore(2)
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(palette.surface)
                            .frame(width: 42, height: 42)
                            .shadow(color: palette.cardShadow, radius: 8, x: 0, y: 3)
                            .overlay(Circle().strokeBorder(palette.border, lineWidth: 1))
                        Image(systemName: notificationManager.isDailyFocusReminderEnabled ? "bell.badge.fill" : "bell")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(palette.textPrimary)
                            .frame(width: 42, height: 42)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 2. Sculptural Deep Nordic Teal Moon & Sky Hero Card
    private var moonSkyHeroCard: some View {
        let moon = AstronomyEngine.lunarTelemetry()
        let nextEv = AstronomyEngine.nextEvent()

        return Button {
            router.openSky(.skyMoon)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(palette.heroGradient)
                    .shadow(color: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.22), radius: 18, x: 0, y: 10)

                // Subtle atmospheric orbital rings
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    .frame(width: 190, height: 190)
                    .offset(x: -110, y: -30)

                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("مرصد السماء الليلة • \(userProfile.selectedCityName)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))

                            Text(moon.phaseNameAr)
                                .font(.title2.bold())
                                .foregroundStyle(.white)

                            Text("الإضاءة \(moon.illuminationPercent)% • شروق \(moon.moonriseLabel) • غروب \(moon.moonsetLabel)")
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.84))
                                .lineLimit(2)
                        }

                        Spacer(minLength: 4)

                        MoonDiscView(phaseFraction: moon.phaseFraction, size: 84)
                    }

                    HStack(spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                            Text("\(nextEv.titleAr) • \(nextEv.displayDateAr)")
                                .font(.caption2.bold())
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.white.opacity(0.16)))
                        .foregroundStyle(.white)

                        Spacer()

                        MadarCircularArrowBadge(
                            background: .white,
                            foreground: Color(red: 0.031, green: 0.184, blue: 0.231),
                            size: 36
                        )
                    }
                }
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 3. Mint-Ice 3-Column Balance & Focus Overview Card
    private var balanceOverviewCard: some View {
        let completedCount = todayPriorities.filter(\.isCompleted).count
        let totalCount = max(todayPriorities.count, 1)
        let habitsDone = habits.filter(\.isCompletedToday).count

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("ملخص التوازن والتركيز")
                    .font(.headline.bold())
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text(shortArabicDate)
                    .font(.caption2.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(palette.surface))
                    .foregroundStyle(palette.textSecondary)
            }

            HStack(spacing: 10) {
                overviewMetricTile(
                    title: "النوم",
                    icon: "moon.zzz.fill",
                    value: sleepMixer.isPlayingAny ? "\(sleepMixer.activeVolumes.count) نشط" : "\(sleepMixer.tracks.count) صوت",
                    footnote: sleepMixer.isPlayingAny ? "يعمل الآن" : "AVAudio",
                    footnoteColor: palette.successGreen
                ) {
                    router.openFocus(.sleep)
                }

                overviewMetricTile(
                    title: "الأولويات",
                    icon: "checklist",
                    value: "\(completedCount)/\(totalCount)",
                    footnote: "\(habitsDone) عادات",
                    footnoteColor: palette.accentBlue
                ) {
                    showMorningRoutine = true
                }

                overviewMetricTile(
                    title: "الطاقة",
                    icon: "bolt.heart.fill",
                    value: "\(Int(energyPercent))%",
                    footnote: selectedMood.label,
                    footnoteColor: palette.successGreen
                ) {
                    router.openFocus(.breathing)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(palette.mintSurface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(palette.border, lineWidth: 1)
        )
    }

    private func overviewMetricTile(
        title: String,
        icon: String,
        value: String,
        footnote: String,
        footnoteColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(palette.textSecondary)
                    Spacer()
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundStyle(palette.accentBlue)
                }

                Text(value)
                    .font(.headline.bold().monospacedDigit())
                    .foregroundStyle(palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(footnote)
                    .font(.caption2.bold())
                    .foregroundStyle(footnoteColor)
                    .lineLimit(1)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(palette.surface)
                    .shadow(color: palette.cardShadow, radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - 4. Quick Access 4-Circle Tools Bar
    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("أدوات آيفون السريعة")
                    .font(.headline.bold())
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Button {
                    router.openMore(0)
                } label: {
                    HStack(spacing: 4) {
                        Text("الكل")
                        Image(systemName: "arrow.left")
                    }
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentBlue)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                quickAccessCircle(icon: "circle.dashed.inset.filled", label: "خريطة الميلاد") {
                    router.openSky(.birthChart)
                }
                quickAccessCircle(icon: "music.note", label: "أصوات النوم") {
                    router.openFocus(.sleep)
                }
                quickAccessCircle(icon: "wind", label: "التنفس") {
                    router.openFocus(.breathing)
                }
                quickAccessCircle(icon: "lock.shield", label: "مفكرة FaceID") {
                    router.navigate(to: .journal)
                }
            }
        }
    }

    private func quickAccessCircle(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(palette.mintSurface)
                        .frame(width: 58, height: 58)
                        .overlay(Circle().strokeBorder(palette.border, lineWidth: 1))
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(palette.accentGold)
                }
                Text(label)
                    .font(.caption2.bold())
                    .foregroundStyle(palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 4a. Daily Zodiac & Energy Highlight Card
    private var dailyZodiacHighlightCard: some View {
        let g = zodiacService.currentGuide
        let sign = zodiacService.selectedSign
        return Button {
            router.openSky(.dailyZodiac)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(palette.heroGradient)
                        .frame(width: 50, height: 50)
                    Text(sign.symbol)
                        .font(.title2)
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("برجك اليومي وطاقة اليوم")
                            .font(.caption.bold())
                            .foregroundStyle(palette.accentBlue)
                        Text("• \(g.energyScore)%")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundStyle(palette.successGreen)
                    }
                    Text("\(g.displayFullName): \(g.headlineAr)")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                        .lineLimit(1)
                    Text("12 برجاً • ويدجت يومي متجدد تلقائياً ومقالات يومية")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(1)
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

    // MARK: - 4b. Native Editorial Articles Strip Card
    private var featuredArticleStripCard: some View {
        let topArticle = articlesService.articles.first
        return Button {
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
                    Text("مجلة مدار • مقالات متجددة")
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentBlue)
                    Text(topArticle?.title ?? "مقالات النوم العميق والفلك والكوكبات")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                        .lineLimit(1)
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

    // MARK: - 4c. Dynamic Over-The-Air Remote Sections (Zero App-Store Resubmission Needed)
    @ViewBuilder
    private var dynamicRemoteSectionsSection: some View {
        if !remoteSections.sections.isEmpty {
            VStack(spacing: 10) {
                ForEach(remoteSections.sections) { section in
                    Button {
                        handleRemoteSectionTap(section)
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(palette.mintSurface)
                                    .frame(width: 44, height: 44)
                                Image(systemName: section.iconName)
                                    .font(.title3)
                                    .foregroundStyle(palette.accentGold)
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(section.badge)
                                    .font(.caption2.bold())
                                    .foregroundStyle(palette.accentBlue)
                                Text(section.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(palette.textPrimary)
                                    .lineLimit(1)
                                Text(section.subtitle)
                                    .font(.caption2)
                                    .foregroundStyle(palette.textSecondary)
                                    .lineLimit(2)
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
            }
        }
    }

    private func handleRemoteSectionTap(_ section: MadarRemoteSectionCard) {
        CoreHapticsEngine.shared.playLightTap()
        switch section.actionType {
        case "sound_mix":
            if let mix = section.soundMixVolumes, !mix.isEmpty {
                _ = sleepMixer.applyMix(mix, isPro: subscriptionManager.isPro)
            }
            router.openFocus(.sleep)
        case "open_sky":
            router.openSky(.skyMoon)
        case "open_birth_chart":
            router.openSky(.birthChart)
        case "open_articles":
            router.openMore(0)
        default:
            selectedRemoteSection = section
        }
    }

    // MARK: - 5. Widgets & Live Activity Banner
    private var widgetsSiriStripCard: some View {
        Button {
            router.openFocus(.pomodoro)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(palette.mintSurface)
                        .frame(width: 44, height: 44)
                    Image(systemName: "apps.iphone")
                        .font(.title3)
                        .foregroundStyle(palette.accentGold)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("5 ويدجت لشاشة القفل + Dynamic Island")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("برجك اليومي • طور القمر • الحدث الفلكي • مؤقت التركيز")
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

    // MARK: - 6. Morning Routine Banner
    private var morningRoutineBanner: some View {
        Button {
            CoreHapticsEngine.shared.playLightTap()
            showMorningRoutine = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(palette.mintSurface)
                        .frame(width: 46, height: 46)
                    Image(systemName: "sunrise.fill")
                        .font(.title3)
                        .foregroundStyle(palette.accentBlue)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("روتين الإطلاق الصباحي (3 دقائق)")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("تنفس سريع ← تحديد المزاج ← اختيار أهم 3 أولويات")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.left")
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentBlue)
            }
            .madarCard(palette, cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 7. Mood & Energy Check-In
    private var moodCheckInCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("مؤشر المزاج والطاقة", systemImage: "gauge.with.dots.needle.67percent")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text("\(Int(energyPercent))%")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(palette.accentBlue)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MoodOption.allCases) { option in
                        let isSelected = selectedMood == option
                        Button {
                            selectedMood = option
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: option.symbol)
                                Text(option.label)
                                    .font(.caption.weight(.semibold))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                            )
                            .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("مستوى طاقتك الآن")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                Slider(value: $energyPercent, in: 10...100, step: 5)
                    .tint(palette.accentGold)
            }

            Button {
                saveMoodEntry(mood: selectedMood, energy: Int(energyPercent))
                CoreHapticsEngine.shared.playSuccessTap()
                syncWidgetSnapshot()
            } label: {
                Text("تسجيل حالة اليوم وتحديث الويدجت")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(palette.accentGold))
                    .foregroundStyle(palette.onAccent)
            }
        }
        .madarCard(palette)
    }

    // MARK: - 8. Daily Priorities
    private var prioritiesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("أهم أولويات اليوم", systemImage: "checklist")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text("\(todayPriorities.filter(\.isCompleted).count)/\(todayPriorities.count)")
                    .font(.caption.bold())
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(palette.mintSurface))
                    .foregroundStyle(palette.accentBlue)
            }

            if todayPriorities.isEmpty {
                Text("أضف حتى 3 مهام رئيسية لتبدأ يومك بوضوح وتركيز.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
            } else {
                ForEach(todayPriorities) { item in
                    HStack(spacing: 10) {
                        Button {
                            item.isCompleted.toggle()
                            CoreHapticsEngine.shared.playLightTap()
                            syncWidgetSnapshot()
                        } label: {
                            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(item.isCompleted ? palette.successGreen : palette.accentGold)
                        }
                        .buttonStyle(.plain)

                        Text(item.title)
                            .font(.subheadline)
                            .strikethrough(item.isCompleted)
                            .foregroundStyle(item.isCompleted ? palette.textSecondary : palette.textPrimary)

                        Spacer()

                        Button {
                            modelContext.delete(item)
                            syncWidgetSnapshot()
                        } label: {
                            Image(systemName: "trash")
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)
                }
            }

            HStack(spacing: 8) {
                TextField("أضف أولوية جديدة...", text: $newPriorityTitle)
                    .textFieldStyle(.plain)
                    .padding(11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)

                Button {
                    let clean = newPriorityTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !clean.isEmpty else { return }
                    modelContext.insert(DailyPriority(title: clean))
                    newPriorityTitle = ""
                    CoreHapticsEngine.shared.playLightTap()
                    syncWidgetSnapshot()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(palette.accentGold)
                }
            }
        }
        .madarCard(palette)
    }

    // MARK: - 9. Daily Habits
    private var habitsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("متتبع العادات اليومية", systemImage: "repeat.circle.fill")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)

            ForEach(habits) { habit in
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(palette.mintSurface)
                            .frame(width: 34, height: 34)
                        Image(systemName: habit.iconName)
                            .font(.caption.bold())
                            .foregroundStyle(palette.accentBlue)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(habit.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(palette.textPrimary)
                        Text("الاستمرارية: \(habit.streakCount) يوم")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                    }

                    Spacer()

                    Button {
                        toggleHabit(habit)
                    } label: {
                        Text(habit.isCompletedToday ? "منجز ✓" : "تفعيل")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(habit.isCompletedToday ? palette.successGreen : palette.surfaceElevated)
                            )
                            .foregroundStyle(habit.isCompletedToday ? Color.white : palette.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .madarCard(palette)
    }

    // MARK: - 10. Energy & Mood Chart
    private var moodChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("منحنى الطاقة والمزاج", systemImage: "chart.xyaxis.line")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Picker("المدى", selection: $chartRangeDays) {
                    Text("7 أيام").tag(7)
                    Text("30 يوماً").tag(30)
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
            }

            let cutoff = Calendar.current.date(byAdding: .day, value: -chartRangeDays, to: Date()) ?? Date()
            let filtered = moods.filter { $0.date >= cutoff }.sorted(by: { $0.date < $1.date })

            if filtered.isEmpty {
                Text("سجّل حالتك اليومية لبناء رسم بياني يوضح أوقات ذروة تركيزك على مدار الأسبوع.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .padding(.vertical, 12)
            } else {
                Chart(filtered) { item in
                    AreaMark(
                        x: .value("التاريخ", item.date),
                        y: .value("الطاقة", item.energyPercent)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [palette.accentBlue.opacity(0.35), palette.accentBlue.opacity(0.02)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("التاريخ", item.date),
                        y: .value("الطاقة", item.energyPercent)
                    )
                    .foregroundStyle(palette.accentGold)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))

                    PointMark(
                        x: .value("التاريخ", item.date),
                        y: .value("الطاقة", item.energyPercent)
                    )
                    .foregroundStyle(palette.accentBlue)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 170)
            }
        }
        .madarCard(palette)
    }

    // MARK: - 11. Daily Affirmation Story Card
    private var affirmationStoryCard: some View {
        let reflection = MadarSeedContent.todayAffirmation()
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("تأكيد اليوم الإيجابي", systemImage: "quote.opening")
                    .font(.headline)
                    .foregroundStyle(palette.accentBlue)
                Spacer()
                Button {
                    storyImageURL = renderStoryPNG(text: reflection)
                } label: {
                    Label("بطاقة ستوري", systemImage: "square.and.arrow.up")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(palette.surfaceElevated))
                        .foregroundStyle(palette.textPrimary)
                }
                .buttonStyle(.plain)
            }

            Text(reflection)
                .font(.body.weight(.medium))
                .foregroundStyle(palette.textPrimary)
                .lineSpacing(5)

            if let storyImageURL {
                ShareLink(item: storyImageURL) {
                    Label("مشاركة بطاقة الستوري جاهزة (1080×1920)", systemImage: "paperplane.fill")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Capsule().fill(palette.accentGold))
                        .foregroundStyle(palette.onAccent)
                }
            }
        }
        .madarCard(palette)
    }

    // MARK: - Helpers
    private var userInitial: String {
        let trimmed = userProfile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if let first = trimmed.first {
            return String(first)
        }
        return "م"
    }

    private var displayHeadlineName: String {
        let trimmed = userProfile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "رحلة مدار اليومية" : trimmed
    }

    private var greetingSubtitle: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "صباح الوضوح،" }
        if hour < 17 { return "طاب يومك،" }
        return "مساء الهدوء،"
    }

    private var arabicDateString: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateStyle = .full
        return f.string(from: Date())
    }

    private var shortArabicDate: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateFormat = "d MMM"
        return f.string(from: Date())
    }

    private var maxStreak: Int {
        max(1, habits.map(\.streakCount).max() ?? 1)
    }

    private func saveMoodEntry(mood: MoodOption, energy: Int) {
        modelContext.insert(MoodEntry(moodScore: mood.rawValue, moodLabel: mood.label, energyPercent: energy))
    }

    private func toggleHabit(_ habit: HabitItem) {
        if habit.isCompletedToday {
            habit.lastCompletedDayKey = ""
            habit.streakCount = max(0, habit.streakCount - 1)
        } else {
            habit.lastCompletedDayKey = todayKey
            habit.streakCount += 1
            CoreHapticsEngine.shared.playSuccessTap()
        }
        syncWidgetSnapshot()
    }

    private func syncWidgetSnapshot() {
        let topPriority = todayPriorities.first(where: { !$0.isCompleted })?.title
            ?? todayPriorities.first?.title
            ?? "حدد أهم مهمة لليوم"
        let moon = AstronomyEngine.lunarTelemetry()
        let nextEv = AstronomyEngine.nextEvent()
        let snapshot = MadarWidgetSnapshot(
            todayMoodLabel: selectedMood.label,
            todayMoodScore: selectedMood.rawValue,
            energyPercent: Int(energyPercent),
            completedPriorities: todayPriorities.filter(\.isCompleted).count,
            totalPriorities: todayPriorities.count,
            topPriorityTitle: topPriority,
            dailyReflection: MadarSeedContent.todayAffirmation(),
            streakDays: maxStreak,
            moonPhaseName: moon.phaseNameAr,
            moonIlluminationPercent: moon.illuminationPercent,
            nextEventTitle: nextEv.titleAr,
            nextEventDateLabel: nextEv.displayDateAr,
            activeSleepMixLabel: sleepMixer.activeSummaryLabel,
            updatedAt: Date()
        )
        AppGroupStore.saveSnapshot(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }

    @MainActor
    private func renderStoryPNG(text: String) -> URL? {
        let card = ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.031, green: 0.184, blue: 0.231),
                    Color(red: 0.075, green: 0.388, blue: 0.459)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            VStack(spacing: 42) {
                Text("مَدار • تركيز وهدوء")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                Text(text)
                    .font(.system(size: 52, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 72)
                Text(arabicDateString)
                    .font(.system(size: 30))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .frame(width: 1080, height: 1920)
        .environment(\.layoutDirection, .rightToLeft)

        let renderer = ImageRenderer(content: card)
        renderer.scale = 1.0
        guard let image = renderer.uiImage, let data = image.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Madar-Story-Card.png")
        try? data.write(to: url, options: .atomic)
        return url
    }
}

private struct MadarRemoteSectionDetailSheet: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let section: MadarRemoteSectionCard
    let onLaunchMix: () -> Void

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(section.badge, systemImage: section.iconName)
                                .font(.caption.bold())
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.white.opacity(0.18)))
                                .foregroundStyle(.white)

                            Text(section.title)
                                .font(.title3.bold())
                                .foregroundStyle(.white)

                            Text(section.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(Color.white.opacity(0.86))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(palette.heroGradient)
                        )

                        if let paragraphs = section.paragraphs, !paragraphs.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, p in
                                    Text(p)
                                        .font(.body)
                                        .foregroundStyle(palette.textPrimary)
                                        .lineSpacing(7)
                                }
                            }
                            .madarCard(palette)
                        }

                        if let highlights = section.highlights, !highlights.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("أبرز المزايا والنقاط", systemImage: "checkmark.seal.fill")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(palette.accentBlue)

                                ForEach(Array(highlights.enumerated()), id: \.offset) { _, item in
                                    HStack(alignment: .top, spacing: 8) {
                                        Circle()
                                            .fill(palette.accentGold)
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 7)
                                        Text(item)
                                            .font(.subheadline)
                                            .foregroundStyle(palette.textPrimary)
                                    }
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(palette.mintSurface))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
                        }

                        if let mix = section.soundMixVolumes, !mix.isEmpty {
                            Button(action: onLaunchMix) {
                                Label("تشغيل الخلطة الصوتية الآن", systemImage: "headphones")
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Capsule().fill(palette.accentGold))
                                    .foregroundStyle(palette.onAccent)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .navigationTitle(section.badge)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
    }
}
