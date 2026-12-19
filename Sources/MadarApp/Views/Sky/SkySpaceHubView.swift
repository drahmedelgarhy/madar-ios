import SwiftUI

enum SkySpaceSection: String, CaseIterable, Identifiable {
    case skyMoon = "السماء والقمر"
    case calendarNasa = "التقويم وناسا"
    case encyclopedia = "الكواكب والأدوات"

    var id: String { rawValue }
}

struct SkySpaceHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var section: SkySpaceSection = .skyMoon

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    Picker("القسم", selection: $section) {
                        ForEach(SkySpaceSection.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    ScrollView {
                        VStack(spacing: 16) {
                            switch section {
                            case .skyMoon:
                                SkyMoonView()
                            case .calendarNasa:
                                SpaceCalendarView()
                            case .encyclopedia:
                                SpaceEncyclopediaView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("السماء والفضاء")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SkyMoonView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile

    @State private var selectedDate: Date = Date()

    private var palette: MadarPalette { themeManager.palette }
    private var moon: LunarTelemetry { AstronomyEngine.lunarTelemetry(for: selectedDate) }
    private var milestones: [MoonMilestone] { AstronomyEngine.upcomingMoonMilestones(from: selectedDate) }

    var body: some View {
        VStack(spacing: 16) {
            // Interactive Night Sky Dome
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("خريطة السماء — \(userProfile.selectedCityName)", systemImage: "scope")
                        .font(.headline)
                        .foregroundStyle(palette.accentBlue)
                    Spacer()
                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                        .labelsHidden()
                        .tint(palette.accentGold)
                }

                SkyDomeMapView(date: selectedDate)
                    .frame(height: 230)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .madarCard(palette)

            // Live Moon Phase Card
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("طور القمر اليوم")
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentGold)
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
                MoonDiscView(phaseFraction: moon.phaseFraction, size: 88)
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
                            MoonDiscView(phaseFraction: ms.phaseFraction, size: 38)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ms.titleAr)
                                    .font(.caption.bold())
                                    .foregroundStyle(palette.textPrimary)
                                Text(ms.dateLabel)
                                    .font(.caption2)
                                    .foregroundStyle(palette.accentGold)
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))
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
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.nameAr)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentGold)
                            Text(p.visibilityTipAr)
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .padding(.vertical, 3)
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
                    Color(red: 0.08, green: 0.20, blue: 0.44),
                    Color(red: 0.02, green: 0.05, blue: 0.14)
                ],
                center: .center,
                startRadius: 10,
                endRadius: 210
            )

            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let maxR = min(size.width, size.height) * 0.42

                // Coordinate circles
                for mult in [0.45, 0.72, 1.0] {
                    let r = maxR * mult
                    ctx.stroke(
                        Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                        with: .color(Color.white.opacity(mult == 1.0 ? 0.22 : 0.10)),
                        style: StrokeStyle(lineWidth: 1, dash: mult == 1.0 ? [4, 4] : [])
                    )
                }

                // Deterministic subtle starfield
                for i in 0..<38 {
                    let fx = Double((i * 73) % 100) / 100.0
                    let fy = Double((i * 41) % 100) / 100.0
                    let pt = CGPoint(x: fx * size.width, y: fy * size.height)
                    let dotR = i % 5 == 0 ? 1.8 : 1.0
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: pt.x, y: pt.y, width: dotR, height: dotR)),
                        with: .color(Color.white.opacity(i % 4 == 0 ? 0.85 : 0.4))
                    )
                }

                // Plot key solar system bodies by date angle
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
            // NASA APOD Card
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("صورة الفضاء اليومية • NASA", systemImage: "photo.on.rectangle.angled")
                        .font(.headline)
                        .foregroundStyle(palette.accentGold)
                    Spacer()
                    Button {
                        Task { await nasaService.refresh() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundStyle(palette.accentGold)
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
                                .clipShape(RoundedRectangle(cornerRadius: 14))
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

            // Upcoming Celestial Events Calendar
            VStack(alignment: .leading, spacing: 12) {
                Label("التقويم الفلكي والتنبيهات", systemImage: "calendar.badge.clock")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                if let msg = notificationManager.statusMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(palette.accentGold)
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
                                    .foregroundStyle(palette.accentGold)
                            }
                            Spacer()
                            Button {
                                Task { await notificationManager.toggleEventAlert(event) }
                            } label: {
                                Label(isAlertOn ? "مفعّل" : "نبّهني", systemImage: isAlertOn ? "bell.fill" : "bell")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(isAlertOn ? palette.accentGold : palette.surfaceElevated))
                                    .foregroundStyle(isAlertOn ? Color.black : palette.textPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(event.descriptionAr)
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated.opacity(0.75)))
                }
            }
            .madarCard(palette)
        }
    }

    private var nasaFallbackBanner: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.09, green: 0.24, blue: 0.50), Color(red: 0.03, green: 0.07, blue: 0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            VStack(spacing: 6) {
                Image(systemName: "globe.europe.africa.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(palette.accentGold)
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
            // Planet Comparison Tool
            VStack(alignment: .leading, spacing: 12) {
                Label("مقارنة الكواكب العلمية", systemImage: "circle.grid.2x1.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)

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
                    .foregroundStyle(palette.accentGold)
            }
            .madarCard(palette)

            // Astronomical Distance Converter
            VStack(alignment: .leading, spacing: 10) {
                Label("محوّل المسافات الفضائية", systemImage: "ruler.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                TextField("أدخل المسافة بالسنة الضوئية (مثلاً 4.24)", text: $lightYearsInput)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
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

            // Solar System Cards
            VStack(alignment: .leading, spacing: 10) {
                Label("موسوعة المجموعة الشمسية", systemImage: "globe.americas.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                ForEach(AstronomyEngine.planets) { p in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("\(p.nameAr) (\(p.nameEn))")
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentGold)
                            Spacer()
                            Text(p.typeAr)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(palette.surfaceElevated))
                                .foregroundStyle(palette.textSecondary)
                        }
                        Text(p.factAr)
                            .font(.caption)
                            .foregroundStyle(palette.textPrimary)
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated.opacity(0.65)))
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
