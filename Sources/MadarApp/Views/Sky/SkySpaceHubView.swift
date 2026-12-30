import SwiftUI

enum SkySpaceSection: String, CaseIterable, Identifiable {
    case skyMoon = "السماء والقمر"
    case dailyZodiac = "برجك اليومي"
    case birthChart = "خريطة الميلاد"
    case calendarNasa = "التقويم وناسا"
    case encyclopedia = "الكواكب"

    var id: String { rawValue }
}

struct SkySpaceHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(NasaApodService.self) private var nasaService
    @Environment(SleepSoundMixerEngine.self) private var sleepMixer
    @Environment(DailyZodiacService.self) private var zodiacService
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(MadarNavigationRouter.self) private var router

    @State private var searchQuery: String = ""
    @State private var selectedDate: Date = Date()

    private var palette: MadarPalette { themeManager.palette }

    private var trimmedSearch: String {
        searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        @Bindable var bindRouter = router
        NavigationStack {
            ZStack(alignment: .top) {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        nordicDarkHeader

                        VStack(spacing: 16) {
                            if !trimmedSearch.isEmpty {
                                liveSearchResultsSection
                            } else {
                                sectionPillBar(selection: $bindRouter.skySection)
                                if bindRouter.skySection == .skyMoon {
                                    editorialBentoGrid
                                }

                                switch bindRouter.skySection {
                                case .skyMoon:
                                    SkyMoonView(selectedDate: $selectedDate)
                                case .dailyZodiac:
                                    DailyZodiacEnergyView()
                                case .birthChart:
                                    BirthSkyChartView()
                                case .calendarNasa:
                                    SpaceCalendarView()
                                case .encyclopedia:
                                    SpaceEncyclopediaView()
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 28)
                        .background(
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .fill(palette.bgTop)
                        )
                        .offset(y: -22)
                    }
                }
                .ignoresSafeArea(edges: .top)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Deep Nordic Teal Curved Top Header
    private var nordicDarkHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.caption)
                    Text(userProfile.selectedCityName)
                        .font(.caption.bold())
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white.opacity(0.14)))
                .foregroundStyle(.white)

                Spacer()

                Button {
                    Task { await nasaService.refresh() }
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    Circle()
                        .fill(Color.white.opacity(0.14))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "arrow.clockwise")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                        )
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("استكشف السماء")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("والنوم العميق")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
            }

            // Crisp White Pill Search Bar
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color(red: 0.36, green: 0.47, blue: 0.50))
                    TextField("ابحث عن كوكب، ظاهرة، أو صوت...", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .foregroundStyle(Color(red: 0.031, green: 0.184, blue: 0.231))
                    if !searchQuery.isEmpty {
                        Button {
                            searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color(red: 0.36, green: 0.47, blue: 0.50))
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color.white))

                Button {
                    withAnimation {
                        let all = SkySpaceSection.allCases
                        if let idx = all.firstIndex(of: router.skySection) {
                            router.skySection = all[(idx + 1) % all.count]
                        }
                    }
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: "slider.horizontal.3")
                                .font(.subheadline.bold())
                                .foregroundStyle(Color(red: 0.031, green: 0.184, blue: 0.231))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 60)
        .padding(.bottom, 42)
        .background(palette.heroGradient)
    }

    // MARK: - Editorial Bento Grid (Screen 2)
    private var editorialBentoGrid: some View {
        VStack(spacing: 14) {
            // Featured 360° Interactive Sky Dome Card
            ZStack(alignment: .bottomLeading) {
                SkyDomeMapView(date: selectedDate)
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                LinearGradient(
                    colors: [Color.black.opacity(0.05), Color(red: 0.02, green: 0.12, blue: 0.16).opacity(0.88)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .allowsHitTesting(false)

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("فلك علمي تفاعلي 360°")
                            .font(.caption2.bold())
                            .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                        Text("خريطة السماء والكواكب الآن")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                        Text("مواقع الكواكب، القمر، وحالة الرصد لمدينة \(userProfile.selectedCityName)")
                            .font(.caption2)
                            .foregroundStyle(Color.white.opacity(0.82))
                    }

                    Spacer()

                    Button {
                        withAnimation { router.skySection = .skyMoon }
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        MadarCircularArrowBadge(size: 36)
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
            .overlay(alignment: .topTrailing) {
                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .padding(10)
            }

            // Two-Column Bento Cards: Sleep Sounds + Space Academy
            HStack(spacing: 12) {
                Button {
                    router.openFocus(.sleep)
                } label: {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(
                            colors: [
                                Color(red: 0.04, green: 0.14, blue: 0.19),
                                Color(red: 0.13, green: 0.25, blue: 0.27)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(Color.white.opacity(0.14))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                            .padding(14)

                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("أصوات النوم")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                Text("\(sleepMixer.tracks.count) صوتاً + دمج")
                                    .font(.caption2)
                                    .foregroundStyle(Color.white.opacity(0.80))
                            }
                            Spacer(minLength: 4)
                            MadarCircularArrowBadge(size: 30)
                        }
                        .padding(14)
                    }
                    .frame(height: 152)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation { router.skySection = .birthChart }
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(
                            colors: [
                                Color(red: 0.03, green: 0.18, blue: 0.28),
                                Color(red: 0.07, green: 0.35, blue: 0.45)
                            ],
                            startPoint: .topTrailing,
                            endPoint: .bottomLeading
                        )
                        Image(systemName: "circle.dashed.inset.filled")
                            .font(.system(size: 54))
                            .foregroundStyle(Color.white.opacity(0.14))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                            .padding(14)

                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("خريطة الميلاد")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                Text("سماء ميلادك 360°")
                                    .font(.caption2)
                                    .foregroundStyle(Color.white.opacity(0.80))
                            }
                            Spacer(minLength: 4)
                            MadarCircularArrowBadge(size: 30)
                        }
                        .padding(14)
                    }
                    .frame(height: 152)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            // Mint-Ice Horizontal Banner: Calculators & Articles
            Button {
                router.openMore(0)
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("مجلة مدار ومقالات الفلك والنوم")
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.textPrimary)
                        Text("مقالات متجددة عن الكوكبات، الرصد الليلي، والتركيز")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                    }
                    Spacer()
                    MadarCircularArrowBadge(
                        background: palette.surface,
                        foreground: palette.accentGold,
                        size: 34
                    )
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(palette.mintSurface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(palette.border, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func sectionPillBar(selection: Binding<SkySpaceSection>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(SkySpaceSection.allCases) { item in
                    let isSelected = selection.wrappedValue == item
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selection.wrappedValue = item
                        }
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Text(item.rawValue)
                            .font(.caption.bold())
                            .lineLimit(1)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                Capsule().fill(isSelected ? palette.accentGold : palette.surface)
                            )
                            .overlay(
                                Capsule().strokeBorder(palette.border, lineWidth: isSelected ? 0 : 1)
                            )
                            .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Live Search Across Planets, Events & Sleep Tracks
    private var liveSearchResultsSection: some View {
        let matchingPlanets = AstronomyEngine.planets.filter {
            $0.nameAr.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.nameEn.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.factAr.localizedCaseInsensitiveContains(trimmedSearch)
        }
        let matchingEvents = AstronomyEngine.eventsCalendar.filter {
            $0.titleAr.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.descriptionAr.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.categoryAr.localizedCaseInsensitiveContains(trimmedSearch)
        }
        let matchingSounds = sleepMixer.tracks.filter {
            $0.title.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.subtitle.localizedCaseInsensitiveContains(trimmedSearch)
        }
        let matchingSigns = MadarZodiacSign.allCases.filter {
            $0.nameAr.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.fullNameAr.localizedCaseInsensitiveContains(trimmedSearch)
                || $0.elementAr.localizedCaseInsensitiveContains(trimmedSearch)
        }

        return VStack(alignment: .leading, spacing: 14) {
            if matchingPlanets.isEmpty && matchingEvents.isEmpty && matchingSounds.isEmpty && matchingSigns.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.title2)
                        .foregroundStyle(palette.textSecondary)
                    Text("لم نجد نتائج مطابقة لـ «\(trimmedSearch)»")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("جرّب البحث عن: المشتري، زحل، البدر، شهب، مطر، أو بابور الجاز.")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .madarCard(palette)
            }

            if !matchingSigns.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("برجك اليومي وطاقة اليوم (\(matchingSigns.count))")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    ForEach(matchingSigns) { sign in
                        Button {
                            zodiacService.selectSign(sign)
                            searchQuery = ""
                            withAnimation { router.skySection = .dailyZodiac }
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(palette.mintSurface).frame(width: 40, height: 40)
                                    Text(sign.symbol).font(.title3)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sign.fullNameAr)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(palette.textPrimary)
                                    Text("\(sign.elementAr) • \(sign.dateRangeAr)")
                                        .font(.caption2)
                                        .foregroundStyle(palette.textSecondary)
                                }
                                Spacer()
                                MadarCircularArrowBadge(background: palette.mintSurface, foreground: palette.accentGold, size: 30)
                            }
                            .madarCard(palette, cornerRadius: 18)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !matchingPlanets.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("الكواكب (\(matchingPlanets.count))")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    ForEach(matchingPlanets) { planet in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(planet.nameAr) (\(planet.nameEn)) • \(planet.typeAr)")
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentBlue)
                            Text(planet.factAr)
                                .font(.caption)
                                .foregroundStyle(palette.textPrimary)
                            Text(planet.visibilityTipAr)
                                .font(.caption2)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .madarCard(palette, cornerRadius: 18)
                    }
                }
            }

            if !matchingEvents.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("الظواهر الفلكية (\(matchingEvents.count))")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    ForEach(matchingEvents) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.titleAr)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentBlue)
                            Text("\(event.displayDateAr) • \(event.categoryAr)")
                                .font(.caption2.bold())
                                .foregroundStyle(palette.textSecondary)
                            Text(event.descriptionAr)
                                .font(.caption)
                                .foregroundStyle(palette.textPrimary)
                        }
                        .madarCard(palette, cornerRadius: 18)
                    }
                }
            }

            if !matchingSounds.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("أصوات النوم (\(matchingSounds.count))")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    ForEach(matchingSounds) { track in
                        Button {
                            sleepMixer.startPreview(for: track, isPro: subscriptionManager.isPro)
                            router.openFocus(.sleep)
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle().fill(palette.mintSurface).frame(width: 40, height: 40)
                                    Image(systemName: track.iconName).foregroundStyle(palette.accentGold)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(track.title)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(palette.textPrimary)
                                    Text(track.subtitle)
                                        .font(.caption2)
                                        .foregroundStyle(palette.textSecondary)
                                }
                                Spacer()
                                Text("معاينة 5ث")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(palette.accentGold))
                                    .foregroundStyle(palette.onAccent)
                            }
                            .madarCard(palette, cornerRadius: 18)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct SkyMoonView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Binding var selectedDate: Date

    private var palette: MadarPalette { themeManager.palette }
    private var moon: LunarTelemetry { AstronomyEngine.lunarTelemetry(for: selectedDate) }
    private var milestones: [MoonMilestone] { AstronomyEngine.upcomingMoonMilestones(from: selectedDate) }

    var body: some View {
        VStack(spacing: 16) {
            // Live Moon Phase Card
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("طور القمر اليوم")
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentBlue)
                    Text("\(moon.phaseNameAr) • \(moon.illuminationPercent)%")
                        .font(.title3.bold())
                        .foregroundStyle(palette.textPrimary)
                    Text("شروق: \(moon.moonriseLabel) • غروب: \(moon.moonsetLabel)")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    Text("عمر القمر: \(String(format: "%.1f", moon.ageDays)) يوم • البعد: \(moon.distanceKm) كم")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
                Spacer()
                MoonDiscView(phaseFraction: moon.phaseFraction, size: 84)
            }
            .madarCard(palette)

            // Monthly Moon Phases
            VStack(alignment: .leading, spacing: 12) {
                Label("تقويم أطوار القمر القادمة", systemImage: "moon.circle.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(milestones) { ms in
                        HStack(spacing: 10) {
                            MoonDiscView(phaseFraction: ms.phaseFraction, size: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ms.titleAr)
                                    .font(.caption.bold())
                                    .foregroundStyle(palette.textPrimary)
                                Text(ms.dateLabel)
                                    .font(.caption2.bold())
                                    .foregroundStyle(palette.accentBlue)
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.surfaceElevated))
                    }
                }
            }
            .madarCard(palette)

            // Naked-eye visible planets
            VStack(alignment: .leading, spacing: 10) {
                Label("دليل رصد الكواكب بالعين المجردة", systemImage: "binoculars.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                ForEach(["venus", "jupiter", "saturn", "mars"], id: \.self) { pid in
                    if let p = AstronomyEngine.planets.first(where: { $0.id == pid }) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(p.nameAr)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentBlue)
                            Text(p.visibilityTipAr)
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.surfaceElevated))
                    }
                }
            }
            .madarCard(palette)
        }
    }
}

struct SkyDomeMapView: View {
    let date: Date

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    Color(red: 0.06, green: 0.28, blue: 0.36),
                    Color(red: 0.02, green: 0.11, blue: 0.16)
                ],
                center: .center,
                startRadius: 10,
                endRadius: 210
            )

            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let maxR = min(size.width, size.height) * 0.42

                for mult in [0.45, 0.72, 1.0] {
                    let r = maxR * mult
                    ctx.stroke(
                        Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                        with: .color(Color.white.opacity(mult == 1.0 ? 0.24 : 0.12)),
                        style: StrokeStyle(lineWidth: 1, dash: mult == 1.0 ? [4, 4] : [])
                    )
                }

                for i in 0..<38 {
                    let fx = Double((i * 73) % 100) / 100.0
                    let fy = Double((i * 41) % 100) / 100.0
                    let pt = CGPoint(x: fx * size.width, y: fy * size.height)
                    let dotR = i % 5 == 0 ? 1.8 : 1.0
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: pt.x, y: pt.y, width: dotR, height: dotR)),
                        with: .color(Color.white.opacity(i % 4 == 0 ? 0.85 : 0.42))
                    )
                }

                let bodies: [(String, Double, Color, CGFloat)] = [
                    ("الشمس", Double(Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1), .yellow, 7),
                    ("القمر", AstronomyEngine.lunarTelemetry(for: date).phaseFraction * 360.0, .white, 6),
                    ("المشتري", AstronomyEngine.planets[4].currentSkyAngleDegrees(for: date), Color(red: 0.91, green: 0.77, blue: 0.36), 6),
                    ("زحل", AstronomyEngine.planets[5].currentSkyAngleDegrees(for: date), Color(red: 0.85, green: 0.76, blue: 0.55), 5),
                    ("المريخ", AstronomyEngine.planets[3].currentSkyAngleDegrees(for: date), Color(red: 0.89, green: 0.48, blue: 0.36), 5)
                ]

                for (idx, body) in bodies.enumerated() {
                    let rad = (body.1 - 90.0) * .pi / 180.0
                    let orbitR = maxR * (0.42 + Double(idx) * 0.13)
                    let px = center.x + cos(rad) * orbitR
                    let py = center.y + sin(rad) * orbitR
                    let dot = CGRect(x: px - body.3, y: py - body.3, width: body.3 * 2, height: body.3 * 2)
                    ctx.fill(Path(ellipseIn: dot), with: .color(body.2))
                    ctx.draw(
                        Text(body.0).font(.system(size: 10, weight: .bold)).foregroundColor(.white),
                        at: CGPoint(x: px, y: py - body.3 - 9)
                    )
                }
            }
        }
    }
}

struct SpaceCalendarView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(NasaApodService.self) private var nasaService
    @Environment(CelestialNotificationManager.self) private var notificationManager

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("صورة الفضاء اليومية • NASA", systemImage: "photo.on.rectangle.angled")
                        .font(.headline)
                        .foregroundStyle(palette.accentBlue)
                    Spacer()
                    Button {
                        Task { await nasaService.refresh() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundStyle(palette.accentBlue)
                    }
                }

                if let urlStr = nasaService.currentItem.url,
                   nasaService.currentItem.mediaType == "image",
                   let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(height: 185)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        default:
                            nasaFallbackBanner
                        }
                    }
                } else {
                    nasaFallbackBanner
                }

                Text(nasaService.currentItem.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.textPrimary)
                Text(nasaService.currentItem.explanation)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .lineLimit(5)
                    .lineSpacing(4)
            }
            .madarCard(palette)

            VStack(alignment: .leading, spacing: 12) {
                Label("التقويم الفلكي والتنبيهات", systemImage: "calendar.badge.clock")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                if let msg = notificationManager.statusMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(palette.accentBlue)
                }

                ForEach(AstronomyEngine.upcomingEvents()) { event in
                    let isAlertOn = notificationManager.scheduledEventIDs.contains(event.id)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(event.titleAr)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(palette.textPrimary)
                                Text("\(event.displayDateAr) • \(event.categoryAr)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(palette.accentBlue)
                            }
                            Spacer()
                            Button {
                                Task { await notificationManager.toggleEventAlert(event) }
                            } label: {
                                Label(isAlertOn ? "مفعّل" : "نبّهني", systemImage: isAlertOn ? "bell.fill" : "bell")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(isAlertOn ? palette.accentGold : palette.surface))
                                    .foregroundStyle(isAlertOn ? palette.onAccent : palette.textPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(event.descriptionAr)
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.surfaceElevated))
                }
            }
            .madarCard(palette)
        }
    }

    private var nasaFallbackBanner: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.heroGradient)
            VStack(spacing: 6) {
                Image(systemName: "globe.europe.africa.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                Text("مختارات الفضاء العلمية اليومية")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            }
        }
        .frame(height: 150)
    }
}

struct SpaceEncyclopediaView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var planetAId = "earth"
    @State private var planetBId = "jupiter"
    @State private var lightYearsInput = "4.24"

    private var palette: MadarPalette { themeManager.palette }
    private var planetA: PlanetInfo { AstronomyEngine.planets.first(where: { $0.id == planetAId }) ?? AstronomyEngine.planets[2] }
    private var planetB: PlanetInfo { AstronomyEngine.planets.first(where: { $0.id == planetBId }) ?? AstronomyEngine.planets[4] }

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label("مقارنة الكواكب العلمية", systemImage: "circle.grid.2x1.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentBlue)

                HStack {
                    Picker("الكوكب الأول", selection: $planetAId) {
                        ForEach(AstronomyEngine.planets) { p in Text(p.nameAr).tag(p.id) }
                    }
                    .pickerStyle(.menu)
                    .tint(palette.accentGold)

                    Text("مقابل")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)

                    Picker("الكوكب الثاني", selection: $planetBId) {
                        ForEach(AstronomyEngine.planets) { p in Text(p.nameAr).tag(p.id) }
                    }
                    .pickerStyle(.menu)
                    .tint(palette.accentBlue)
                }

                comparisonRow("القطر (كم)", "\(planetA.diameterKm)", "\(planetB.diameterKm)")
                comparisonRow("الحرارة المتوسطة", "\(planetA.avgTempC)°م", "\(planetB.avgTempC)°م")
                comparisonRow("عدد الأقمار", "\(planetA.moonsCount)", "\(planetB.moonsCount)")
                comparisonRow("البعد (وحدة فلكية)", String(format: "%.2f", planetA.distanceAU), String(format: "%.2f", planetB.distanceAU))

                let ratio = Double(planetB.diameterKm) / Double(max(1, planetA.diameterKm))
                Text("النتيجة: قطر \(planetB.nameAr) يعادل \(String(format: "%.2f", ratio)) مرة قطر \(planetA.nameAr).")
                    .font(.caption.bold())
                    .foregroundStyle(palette.accentBlue)
            }
            .madarCard(palette)

            VStack(alignment: .leading, spacing: 10) {
                Label("محوّل المسافات الفضائية", systemImage: "ruler.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                TextField("أدخل المسافة بالسنة الضوئية (مثلاً 4.24)", text: $lightYearsInput)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.plain)
                    .padding(11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)

                let ly = Double(lightYearsInput.replacingOccurrences(of: ",", with: ".")) ?? 0
                let au = ly * 63_241.077
                let trillionKm = ly * 9.461

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("بوحدة AU الفلكية")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                        Text(String(format: "%.0f AU", au))
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.accentGold)
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 2) {
                        Text("بتريليون كيلومتر")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                        Text(String(format: "%.2f تريليون كم", trillionKm))
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.accentBlue)
                    }
                }
            }
            .madarCard(palette)

            VStack(alignment: .leading, spacing: 10) {
                Label("موسوعة المجموعة الشمسية", systemImage: "globe.americas.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                ForEach(AstronomyEngine.planets) { p in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("\(p.nameAr) (\(p.nameEn))")
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentBlue)
                            Spacer()
                            Text(p.typeAr)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(palette.surface))
                                .foregroundStyle(palette.textSecondary)
                        }
                        Text(p.factAr)
                            .font(.caption)
                            .foregroundStyle(palette.textPrimary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.surfaceElevated))
                }
            }
            .madarCard(palette)
        }
    }

    private func comparisonRow(_ label: String, _ valA: String, _ valB: String) -> some View {
        HStack {
            Text(valA)
                .font(.caption.bold())
                .foregroundStyle(palette.accentGold)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(label)
                .font(.caption2)
                .foregroundStyle(palette.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
            Text(valB)
                .font(.caption.bold())
                .foregroundStyle(palette.accentBlue)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.vertical, 4)
    }
}
