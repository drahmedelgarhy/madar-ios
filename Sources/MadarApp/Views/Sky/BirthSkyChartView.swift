import SwiftUI

struct BirthSkyChartView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile

    @State private var selectedBodyID: String = "sun"
    @State private var exportedChartURL: URL?

    private var palette: MadarPalette { themeManager.palette }

    private var snapshot: BirthSkyChartSnapshot {
        AstronomyEngine.birthSkyChart(for: userProfile.birthDate, cityName: userProfile.selectedCityName)
    }

    private var selectedBody: BirthSkyBodyPosition {
        snapshot.bodies.first(where: { $0.id == selectedBodyID }) ?? snapshot.bodies[0]
    }

    var body: some View {
        @Bindable var bindProfile = userProfile
        VStack(spacing: 16) {
            // Birth Date & Time Picker Card
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("خريطة سماء يوم ميلادك 360°")
                            .font(.headline.bold())
                            .foregroundStyle(palette.textPrimary)
                        Text("رسم فلكي علمي لمواقع الشمس والقمر والكواكب والكوكبات الإثني عشر لحظة ميلادك.")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    }
                    Spacer()
                }

                HStack {
                    Label("تاريخ الميلاد", systemImage: "calendar")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.textPrimary)
                    Spacer()
                    DatePicker(
                        "",
                        selection: $bindProfile.birthDate,
                        in: ...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .labelsHidden()
                    .tint(palette.accentGold)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.surfaceElevated))
            }
            .madarCard(palette)

            // Sculptural 360° Interactive Ecliptic Wheel Hero
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("دائرة البروج السماوية • \(userProfile.selectedCityName)")
                            .font(.caption.bold())
                            .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                        Text(formattedBirthDate)
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Button {
                        exportedChartURL = renderBirthChartPNG()
                        CoreHapticsEngine.shared.playSuccessTap()
                    } label: {
                        Label("حفظ كصورة", systemImage: "square.and.arrow.up")
                            .font(.caption2.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.white.opacity(0.18)))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }

                BirthSkyWheelCanvas(
                    snapshot: snapshot,
                    selectedBodyID: selectedBodyID
                )
                .frame(height: 300)

                Text(snapshot.scientificSummaryAr)
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.86))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(4)

                if let exportedChartURL {
                    ShareLink(item: exportedChartURL) {
                        Label("مشاركة بطاقة خريطة سمائك الآن", systemImage: "paperplane.fill")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.white))
                            .foregroundStyle(Color(red: 0.031, green: 0.184, blue: 0.231))
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(palette.heroGradient)
                    .shadow(color: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.22), radius: 16, x: 0, y: 8)
            )

            // 3-Column Mint Summary Strip
            HStack(spacing: 10) {
                birthMetricTile(
                    title: "الكوكبة الشمسية",
                    value: snapshot.solarConstellation.nameAr,
                    sub: snapshot.solarConstellation.nameEn
                )
                birthMetricTile(
                    title: "قمر ميلادك",
                    value: "\(snapshot.lunarTelemetry.illuminationPercent)%",
                    sub: snapshot.lunarTelemetry.phaseNameAr
                )
                birthMetricTile(
                    title: "الفصل الفلكي",
                    value: snapshot.seasonAr,
                    sub: snapshot.lunarConstellation.nameAr
                )
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(palette.mintSurface))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(palette.border, lineWidth: 1))

            // Solar Constellation Astronomy Spotlight
            VStack(alignment: .leading, spacing: 8) {
                Label("الكوكبة الشمسية: \(snapshot.solarConstellation.nameAr) (\(snapshot.solarConstellation.nameEn))", systemImage: "sun.max.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.accentBlue)
                Text("ألمع نجومها: \(snapshot.solarConstellation.brightestStarAr)")
                    .font(.caption.bold())
                    .foregroundStyle(palette.textPrimary)
                Text(snapshot.solarConstellation.astronomyNoteAr)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .lineSpacing(4)
            }
            .madarCard(palette)

            // Interactive 7 Celestial Bodies Positions List
            VStack(alignment: .leading, spacing: 12) {
                Label("مواقع الأجرام السماوية يوم ميلادك", systemImage: "globe.europe.africa.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                ForEach(snapshot.bodies) { body in
                    let isSelected = selectedBodyID == body.id
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedBodyID = body.id
                        }
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(Self.colorFromHex(body.colorHex))
                                    .frame(width: 14, height: 14)
                                    .overlay(Circle().strokeBorder(Color.black.opacity(0.15), lineWidth: 0.8))

                                Text(body.nameAr)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)

                                Text("(\(body.nameEn))")
                                    .font(.caption2)
                                    .foregroundStyle(isSelected ? palette.onAccent.opacity(0.8) : palette.textSecondary)

                                Spacer()

                                Text("\(body.degreeInSector)° في \(body.constellation.nameAr)")
                                    .font(.caption.bold().monospacedDigit())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule().fill(isSelected ? Color.white.opacity(0.20) : palette.surface)
                                    )
                                    .foregroundStyle(isSelected ? palette.onAccent : palette.accentBlue)
                            }

                            if isSelected {
                                Text(body.roleNoteAr)
                                    .font(.caption)
                                    .foregroundStyle(palette.onAccent.opacity(0.88))
                                    .lineSpacing(3)
                                Text("ألمع نجم في القطاع: \(body.constellation.brightestStarAr)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(palette.onAccent.opacity(0.80))
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .madarCard(palette)

            // Educational Astronomy Note
            Text("ملاحظة علمية: تحسب هذه الخريطة المواقع المدارية الفلكية التقريبية للشمس والقمر والكواكب والكوكبات المسارِية في تاريخ ميلادك لأغراض المعرفة الفلكية والثقافية.")
                .font(.caption2)
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
    }

    private func birthMetricTile(title: String, value: String, sub: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(palette.textSecondary)
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(palette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(sub)
                .font(.caption2)
                .foregroundStyle(palette.accentBlue)
                .lineLimit(1)
        }
        .padding(11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.surface)
                .shadow(color: palette.cardShadow, radius: 5, x: 0, y: 2)
        )
    }

    private var formattedBirthDate: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar")
        f.dateStyle = .long
        f.timeStyle = .short
        return f.string(from: userProfile.birthDate)
    }

    @MainActor
    private func renderBirthChartPNG() -> URL? {
        let card = ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.031, green: 0.184, blue: 0.231),
                    Color(red: 0.075, green: 0.388, blue: 0.459)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )

            VStack(spacing: 34) {
                VStack(spacing: 10) {
                    Text("مَدار • خريطة سماء يوم الميلاد")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                    Text(formattedBirthDate)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)
                }

                BirthSkyWheelCanvas(snapshot: snapshot, selectedBodyID: "sun")
                    .frame(width: 780, height: 780)

                Text(snapshot.scientificSummaryAr)
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 64)

                Text("الكوكبة الشمسية: \(snapshot.solarConstellation.nameAr)  •  طور القمر: \(snapshot.lunarTelemetry.phaseNameAr) (\(snapshot.lunarTelemetry.illuminationPercent)%)")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
            }
            .padding(.vertical, 90)
        }
        .frame(width: 1080, height: 1920)
        .environment(\.layoutDirection, .rightToLeft)

        let renderer = ImageRenderer(content: card)
        renderer.scale = 1.0
        guard let image = renderer.uiImage, let data = image.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Madar-Birth-Sky-Chart.png")
        try? data.write(to: url, options: .atomic)
        return url
    }

    static func colorFromHex(_ hex: String) -> Color {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        return Color(red: r, green: g, blue: b)
    }
}

struct BirthSkyWheelCanvas: View {
    let snapshot: BirthSkyChartSnapshot
    let selectedBodyID: String

    var body: some View {
        ZStack {
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let maxR = min(size.width, size.height) * 0.46
                let outerR = maxR
                let labelRingR = maxR * 0.86
                let innerRingR = maxR * 0.72
                let planetOrbitOuter = maxR * 0.62

                // Outer ecliptic band
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: center.x - outerR, y: center.y - outerR, width: outerR * 2, height: outerR * 2)),
                    with: .color(Color.white.opacity(0.32)),
                    lineWidth: 1.5
                )
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: center.x - innerRingR, y: center.y - innerRingR, width: innerRingR * 2, height: innerRingR * 2)),
                    with: .color(Color.white.opacity(0.24)),
                    lineWidth: 1.2
                )
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: center.x - planetOrbitOuter * 0.62, y: center.y - planetOrbitOuter * 0.62, width: planetOrbitOuter * 1.24, height: planetOrbitOuter * 1.24)),
                    with: .color(Color.white.opacity(0.14)),
                    style: StrokeStyle(lineWidth: 1, dash: [3, 4])
                )

                // 12 ecliptic sectors & Arabic constellation names
                for sector in AstronomyEngine.eclipticConstellations {
                    let startRad = (sector.startDegree - 90.0) * .pi / 180.0
                    let p1 = CGPoint(x: center.x + cos(startRad) * innerRingR, y: center.y + sin(startRad) * innerRingR)
                    let p2 = CGPoint(x: center.x + cos(startRad) * outerR, y: center.y + sin(startRad) * outerR)
                    var divider = Path()
                    divider.move(to: p1)
                    divider.addLine(to: p2)
                    ctx.stroke(divider, with: .color(Color.white.opacity(0.22)), lineWidth: 1)

                    let midRad = (sector.startDegree + 15.0 - 90.0) * .pi / 180.0
                    let lx = center.x + cos(midRad) * labelRingR
                    let ly = center.y + sin(midRad) * labelRingR
                    let isSolar = sector.index == snapshot.solarConstellation.index
                    ctx.draw(
                        Text(sector.nameAr)
                            .font(.system(size: max(9, maxR * 0.08), weight: isSolar ? .heavy : .semibold))
                            .foregroundColor(isSolar ? Color(red: 0.96, green: 0.82, blue: 0.42) : Color.white.opacity(0.84)),
                        at: CGPoint(x: lx, y: ly)
                    )
                }

                // Plot 7 celestial bodies along their exact birth ecliptic longitudes
                for (idx, body) in snapshot.bodies.enumerated() {
                    let rad = (body.longitudeDeg - 90.0) * .pi / 180.0
                    let ringFactor = 0.34 + (Double(idx % 4) * 0.085)
                    let r = maxR * ringFactor
                    let px = center.x + cos(rad) * r
                    let py = center.y + sin(rad) * r

                    // Radial guide tick to ecliptic ring
                    let edgeX = center.x + cos(rad) * innerRingR
                    let edgeY = center.y + sin(rad) * innerRingR
                    var ray = Path()
                    ray.move(to: CGPoint(x: px, y: py))
                    ray.addLine(to: CGPoint(x: edgeX, y: edgeY))
                    let isHighlighted = body.id == selectedBodyID
                    ctx.stroke(
                        ray,
                        with: .color(Color.white.opacity(isHighlighted ? 0.55 : 0.16)),
                        style: StrokeStyle(lineWidth: isHighlighted ? 1.5 : 0.8, dash: [2, 3])
                    )

                    let dotR: CGFloat = isHighlighted ? max(7, maxR * 0.055) : max(5, maxR * 0.04)
                    let color = BirthSkyChartView.colorFromHex(body.colorHex)
                    if isHighlighted {
                        let haloR = dotR * 1.8
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: px - haloR, y: py - haloR, width: haloR * 2, height: haloR * 2)),
                            with: .color(color.opacity(0.28))
                        )
                    }
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: px - dotR, y: py - dotR, width: dotR * 2, height: dotR * 2)),
                        with: .color(color)
                    )

                    ctx.draw(
                        Text(body.nameAr)
                            .font(.system(size: max(8.5, maxR * 0.07), weight: .bold))
                            .foregroundColor(.white),
                        at: CGPoint(x: px, y: py - dotR - 8)
                    )
                }
            }

            // Birth Moon Phase Disc in center
            MoonDiscView(phaseFraction: snapshot.lunarTelemetry.phaseFraction, size: 50)
        }
    }
}
