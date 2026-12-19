import Charts
import SwiftData
import SwiftUI
import WidgetKit

struct TodayDashboardView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(SleepSoundMixerEngine.self) private var sleepMixer
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @Query(sort: \DailyPriority.createdAt, order: .forward) private var allPriorities: [DailyPriority]
    @Query(sort: \HabitItem.sortOrder, order: .forward) private var habits: [HabitItem]

    @State private var selectedMood: MoodOption = .calm
    @State private var energyPercent: Double = 78
    @State private var newPriorityTitle: String = ""
    @State private var showMorningRoutine = false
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

                ScrollView {
                    VStack(spacing: 16) {
                        headerSection
                        moonSkySummaryCard
                        morningRoutineBanner
                        moodCheckInCard
                        prioritiesCard
                        habitsCard
                        moodChartCard
                        affirmationStoryCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("اليوم")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showMorningRoutine) {
                MorningRoutineSheet { mood, energy, priorities in
                    saveMoodEntry(mood: mood, energy: energy)
                    for title in priorities where !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        modelContext.insert(DailyPriority(title: title))
                    }
                    syncWidgetSnapshot()
                }
            }
            .onAppear {
                if let latest = moods.first {
                    energyPercent = Double(latest.energyPercent)
                    if let opt = MoodOption(rawValue: latest.moodScore) {
                        selectedMood = opt
                    }
                }
                syncWidgetSnapshot()
            }
        }
    }

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.title2.bold())
                    .foregroundStyle(palette.textPrimary)
                Text(arabicDateString)
                    .font(.subheadline)
                    .foregroundStyle(palette.textSecondary)
            }
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(palette.accentGold)
                Text("\(maxStreak) يوم")
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.textPrimary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(palette.surfaceElevated))
            .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))
        }
    }

    private var moonSkySummaryCard: some View {
        let moon = AstronomyEngine.lunarTelemetry()
        let nextEv = AstronomyEngine.nextEvent()
        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text("لوحة السماء والقمر • \(userProfile.selectedCityName)")
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentGold)
                Text("\(moon.phaseNameAr) • إضاءة \(moon.illuminationPercent)%")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Text("الحدث القادم: \(nextEv.titleAr) (\(nextEv.displayDateAr))")
                    .font(.caption2)
                    .foregroundStyle(palette.textSecondary)
                    .lineLimit(2)
            }
            Spacer()
            MoonDiscView(phaseFraction: moon.phaseFraction, size: 64)
        }
        .madarCard(palette)
    }

    private var morningRoutineBanner: some View {
        Button {
            CoreHapticsEngine.shared.playLightTap()
            showMorningRoutine = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(palette.accentGold.opacity(0.18))
                        .frame(width: 48, height: 48)
                    Image(systemName: "sunrise.fill")
                        .font(.title3)
                        .foregroundStyle(palette.accentGold)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("روتين الإطلاق الصباحي (3 دقائق)")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    Text("تنفس سريع ← تحديد المزاج ← اختيار أهم 3 أولويات")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.left")
                    .foregroundStyle(palette.accentGold)
            }
            .madarCard(palette)
        }
        .buttonStyle(.plain)
    }

    private var moodCheckInCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("مؤشر المزاج والطاقة", systemImage: "gauge.with.dots.needle.67percent")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text("\(Int(energyPercent))%")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(palette.accentGold)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(MoodOption.allCases) { option in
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
                                Capsule().fill(selectedMood == option ? palette.accentGold : palette.surfaceElevated)
                            )
                            .foregroundStyle(selectedMood == option ? Color.black : palette.textPrimary)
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
                    .padding(.vertical, 11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(palette.accentGold))
                    .foregroundStyle(Color.black)
            }
        }
        .madarCard(palette)
    }

    private var prioritiesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("أهم أولويات اليوم", systemImage: "checklist")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text("\(todayPriorities.filter(\.isCompleted).count)/\(todayPriorities.count)")
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentGold)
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
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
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

    private var habitsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("متتبع العادات اليومية", systemImage: "repeat.circle.fill")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)

            ForEach(habits) { habit in
                HStack(spacing: 12) {
                    Image(systemName: habit.iconName)
                        .foregroundStyle(palette.accentGold)
                        .frame(width: 24)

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
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(habit.isCompletedToday ? palette.successGreen : palette.surfaceElevated)
                            )
                            .foregroundStyle(habit.isCompletedToday ? Color.black : palette.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .madarCard(palette)
    }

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
                            colors: [palette.accentGold.opacity(0.45), palette.accentGold.opacity(0.02)],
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
                    .foregroundStyle(palette.textPrimary)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 170)
            }
        }
        .madarCard(palette)
    }

    private var affirmationStoryCard: some View {
        let reflection = MadarSeedContent.todayAffirmation()
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("تأكيد اليوم الإيجابي", systemImage: "quote.opening")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Spacer()
                Button {
                    storyImageURL = renderStoryPNG(text: reflection)
                } label: {
                    Label("تجهيز بطاقة ستوري", systemImage: "square.and.arrow.up")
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
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.accentGold))
                        .foregroundStyle(Color.black)
                }
            }
        }
        .madarCard(palette)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "صباح الوضوح والتركيز" }
        if hour < 17 { return "طاب يومك بإنجاز هادئ" }
        return "مساء السكينة ومراجعة اليوم"
    }

    private var arabicDateString: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateStyle = .full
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
                    Color(red: 0.047, green: 0.125, blue: 0.278),
                    Color(red: 0.020, green: 0.055, blue: 0.120)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 42) {
                Text("مَدار • تركيز وهدوء")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(Color(red: 0.91, green: 0.77, blue: 0.36))
                Text(text)
                    .font(.system(size: 52, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 72)
                Text(arabicDateString)
                    .font(.system(size: 30))
                    .foregroundStyle(.white.opacity(0.72))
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
