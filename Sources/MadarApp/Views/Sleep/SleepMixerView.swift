import SwiftData
import SwiftUI

struct SleepMixerView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(SleepSoundMixerEngine.self) private var mixer
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(MadarAdMobService.self) private var adManager
    @Environment(\.modelContext) private var modelContext

    @Binding var selectedSection: FocusSubSection

    @Query(sort: \SavedSoundMix.createdAt, order: .reverse) private var savedMixes: [SavedSoundMix]

    @State private var selectedCategoryId: String = "all"
    @State private var showPaywall = false
    @State private var newMixName = ""
    @State private var showSavePrompt = false

    private var palette: MadarPalette { themeManager.palette }
    private let timers = [15, 30, 45, 60]

    private var visibleTracks: [SleepSoundTrack] {
        mixer.tracks(in: selectedCategoryId)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                atmosphericSleepHero

                VStack(alignment: .leading, spacing: 18) {
                    sheetHeaderAndFeatures
                    activeMixerControlsSection
                    previewStatusBanners
                    presetsStripCard
                    categoryFilterPills
                    tracksGridSection
                    savedMixesSection
                    primarySleepSessionCTA
                }
                .padding(.horizontal, 16)
                .padding(.top, 22)
                .padding(.bottom, 30)
                .background(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(palette.bgTop)
                )
                .offset(y: -26)
            }
        }
        .ignoresSafeArea(edges: .top)
        .sheet(isPresented: $showPaywall) {
            MadarProPaywallView()
        }
        .alert("حفظ الخلطة الصوتية", isPresented: $showSavePrompt) {
            TextField("اسم الخلطة (مثلاً: نومي الهادئ)", text: $newMixName)
            Button("إلغاء", role: .cancel) {}
            Button("حفظ") {
                let clean = newMixName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !clean.isEmpty else { return }
                modelContext.insert(SavedSoundMix(name: clean, trackVolumesJSON: mixer.encodedActiveVolumesJSON()))
                newMixName = ""
                CoreHapticsEngine.shared.playSuccessTap()
            }
        }
    }

    // MARK: - Full-Bleed Atmospheric Sleep Hero
    private var atmosphericSleepHero: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.024, green: 0.125, blue: 0.165),
                    Color(red: 0.067, green: 0.243, blue: 0.298),
                    Color(red: 0.204, green: 0.278, blue: 0.275)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { ctx, size in
                for i in 0..<28 {
                    let fx = Double((i * 59 + 11) % 100) / 100.0
                    let fy = Double((i * 31 + 7) % 52) / 100.0
                    let r = i % 4 == 0 ? 2.0 : 1.1
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: fx * size.width, y: fy * size.height, width: r, height: r)),
                        with: .color(Color.white.opacity(0.65))
                    )
                }

                var hill1 = Path()
                hill1.move(to: CGPoint(x: 0, y: size.height))
                hill1.addLine(to: CGPoint(x: 0, y: size.height * 0.72))
                hill1.addQuadCurve(
                    to: CGPoint(x: size.width, y: size.height * 0.68),
                    control: CGPoint(x: size.width * 0.45, y: size.height * 0.54)
                )
                hill1.addLine(to: CGPoint(x: size.width, y: size.height))
                hill1.closeSubpath()
                ctx.fill(hill1, with: .color(Color(red: 0.02, green: 0.09, blue: 0.12).opacity(0.55)))

                var hill2 = Path()
                hill2.move(to: CGPoint(x: 0, y: size.height))
                hill2.addLine(to: CGPoint(x: 0, y: size.height * 0.80))
                hill2.addQuadCurve(
                    to: CGPoint(x: size.width, y: size.height * 0.82),
                    control: CGPoint(x: size.width * 0.65, y: size.height * 0.66)
                )
                hill2.addLine(to: CGPoint(x: size.width, y: size.height))
                hill2.closeSubpath()
                ctx.fill(hill2, with: .color(Color(red: 0.015, green: 0.075, blue: 0.105).opacity(0.75)))
            }

            VStack(spacing: 18) {
                HStack(spacing: 8) {
                    ForEach(FocusSubSection.allCases) { item in
                        let isSelected = selectedSection == item
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedSection = item
                            }
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            Text(item.rawValue)
                                .font(.caption2.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule().fill(isSelected ? Color.white : Color.white.opacity(0.16))
                                )
                                .foregroundStyle(isSelected ? Color(red: 0.031, green: 0.184, blue: 0.231) : .white)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()

                    Button {
                        Task { await mixer.refreshCatalog() }
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Circle()
                            .fill(Color.white.opacity(0.18))
                            .frame(width: 34, height: 34)
                            .overlay {
                                if mixer.isRefreshingCatalog {
                                    ProgressView().tint(.white).scaleEffect(0.7)
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                }
                            }
                    }
                    .buttonStyle(.plain)

                    if mixer.isPlayingAny {
                        Button {
                            mixer.stopAll()
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Image(systemName: "stop.fill")
                                        .font(.caption.bold())
                                        .foregroundStyle(.red)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)

                ZStack {
                    Circle()
                        .fill(Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.68))
                        .frame(width: 138, height: 138)
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    mixer.isPlayingAny
                                        ? Color(red: 0.62, green: 0.90, blue: 0.94)
                                        : Color.white.opacity(0.42),
                                    lineWidth: mixer.isPlayingAny ? 2.5 : 1.5
                                )
                        )

                    VStack(spacing: 4) {
                        if let mins = mixer.sleepTimerMinutesRemaining {
                            Text("\(mins):00")
                                .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(.white)
                        } else if mixer.isPlayingAny {
                            Text("\(mixer.activeVolumes.count) نشط")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                        } else {
                            Text("30:00")
                                .font(.system(size: 32, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(.white)
                        }

                        Text("AVAudioEngine")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color(red: 0.72, green: 0.92, blue: 0.95))
                    }
                }
                .onTapGesture {
                    cycleSleepTimer()
                }
            }
            .padding(.top, 58)
            .padding(.bottom, 50)
        }
        .frame(height: 292)
    }

    // MARK: - Sheet Title + 4 Minimal Feature Tiles
    private var sheetHeaderAndFeatures: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("مزيج النوم العميق")
                        .font(.title2.bold())
                        .foregroundStyle(palette.textPrimary)

                    Text(mixer.isPlayingAny ? mixer.activeSummaryLabel : "مطر + أمواج البحر + شعلة النار + الناي الصيني")
                        .font(.subheadline)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(2)

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(palette.accentBlue)
                        Text("\(mixer.tracks.count) صوتاً استوديو • مكتبة متجددة تلقائياً")
                            .font(.caption.bold())
                            .foregroundStyle(palette.textPrimary)
                    }
                }

                Spacer()

                Button {
                    if mixer.isPlayingAny {
                        if subscriptionManager.isPro {
                            showSavePrompt = true
                        } else {
                            showPaywall = true
                        }
                    } else {
                        _ = mixer.applyMix(["rain_on_window": 0.55, "ocean": 0.45], isPro: subscriptionManager.isPro)
                        CoreHapticsEngine.shared.playSuccessTap()
                    }
                } label: {
                    Circle()
                        .fill(palette.surface)
                        .frame(width: 44, height: 44)
                        .shadow(color: palette.cardShadow, radius: 8, x: 0, y: 3)
                        .overlay(Circle().strokeBorder(palette.border, lineWidth: 1))
                        .overlay(
                            Image(systemName: mixer.isPlayingAny ? "bookmark.fill" : "heart")
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentGold)
                        )
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                featureMiniTile(icon: "music.note", title: "معاينة 5ث", subtitle: "تلقائي") {
                    if let first = visibleTracks.first {
                        mixer.startPreview(for: first, isPro: subscriptionManager.isPro)
                        CoreHapticsEngine.shared.playLightTap()
                    }
                }
                featureMiniTile(
                    icon: "clock",
                    title: "مؤقت ذكي",
                    subtitle: mixer.sleepTimerMinutesRemaining.map { "\($0) د" } ?? "خفوت ناعم"
                ) {
                    cycleSleepTimer()
                }
                featureMiniTile(icon: "moon.fill", title: "خلفية iOS", subtitle: "شاشة مقفلة") {
                    if !mixer.isPlayingAny {
                        _ = mixer.applyMix(["rain_on_window": 0.55, "ocean": 0.45], isPro: subscriptionManager.isPro)
                    }
                    CoreHapticsEngine.shared.playLightTap()
                }
                featureMiniTile(icon: "wind", title: "Haptics", subtitle: "تنفس هادئ") {
                    withAnimation { selectedSection = .breathing }
                    CoreHapticsEngine.shared.playLightTap()
                }
            }
        }
    }

    private func featureMiniTile(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.accentGold)
                Text(title)
                    .font(.caption2.bold())
                    .foregroundStyle(palette.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(palette.textSecondary)
                    .lineLimit(1)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(palette.mintSurface)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Live Active Mixer Sliders & Timer Selector
    private var activeMixerControlsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("تخصيص طبقات الصوت والمؤقت", systemImage: "slider.vertical.3")
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                if mixer.isPlayingAny {
                    Button("إيقاف الكل") {
                        mixer.stopAll()
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.red)
                }
            }

            if !mixer.activeVolumes.isEmpty {
                ForEach(mixer.tracks.filter { mixer.isTrackActive($0.id) }) { track in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Label(track.title, systemImage: track.iconName)
                                .font(.caption.bold())
                                .foregroundStyle(palette.textPrimary)
                            Spacer()
                            Text("\(Int(mixer.volume(for: track.id) * 100))%")
                                .font(.caption.bold().monospacedDigit())
                                .foregroundStyle(palette.accentBlue)
                        }
                        Slider(
                            value: Binding(
                                get: { Double(mixer.volume(for: track.id)) },
                                set: { mixer.setVolume(for: track.id, volume: Float($0)) }
                            ),
                            in: 0.05...1.0
                        )
                        .tint(palette.accentGold)
                    }
                }
            } else {
                Text("ادمج حتى صوتين مجاناً أو افتح دمجاً غير محدود من \(mixer.tracks.count) صوتاً استوديو حقيقياً، مع تشغيل مستمر في الخلفية وتحديث سحابي تلقائي.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .lineSpacing(3)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Text("مؤقت الإيقاف:")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    ForEach(timers, id: \.self) { mins in
                        let selected = mixer.sleepTimerMinutesRemaining == mins
                        Button("\(mins) د") {
                            mixer.setSleepTimer(minutes: selected ? nil : mins)
                            CoreHapticsEngine.shared.playLightTap()
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(selected ? palette.accentGold : palette.surfaceElevated))
                        .foregroundStyle(selected ? palette.onAccent : palette.textPrimary)
                    }
                }
            }

            if let remaining = mixer.sleepTimerMinutesRemaining {
                Text("سيتلاشى الصوت تدريجياً بعد \(remaining) دقيقة")
                    .font(.caption2.bold())
                    .foregroundStyle(palette.accentBlue)
            }

            if let err = mixer.lastError {
                Text(err)
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
        }
        .madarCard(palette, cornerRadius: 22)
    }

    // MARK: - Live 5-Second Preview Banners
    @ViewBuilder
    private var previewStatusBanners: some View {
        if let previewTrack = mixer.previewingTrack {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundStyle(palette.accentBlue)
                    Text("جاري معاينة \(previewTrack.title) • تتوقف خلال \(mixer.previewSecondsRemaining) ث")
                        .font(.caption.bold())
                        .foregroundStyle(palette.textPrimary)
                    Spacer()
                    Button("إيقاف") {
                        mixer.stopPreview()
                        CoreHapticsEngine.shared.playLightTap()
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.red)
                }
                ProgressView(value: mixer.previewProgress)
                    .tint(palette.accentGold)
            }
            .madarCard(palette, cornerRadius: 20)
        }

        if let lockedTrack = mixer.lastPreviewedLockedTrack, !subscriptionManager.isPro, !adManager.isTrackTemporarilyUnlocked(lockedTrack.id) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("أعجبك صوت \(lockedTrack.title)؟")
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.textPrimary)
                        Text("افتح الصوت الآن بإعلان قصير أو اشترك في مدار برو بدون إعلانات.")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                    }
                    Spacer()
                }
                HStack(spacing: 8) {
                    Button {
                        adManager.unlockTrackViaRewardedInterstitial(
                            trackID: lockedTrack.id,
                            isPro: subscriptionManager.isPro
                        ) {
                            _ = mixer.toggleTrack(lockedTrack, isPro: true)
                            mixer.dismissLockedPreviewBanner()
                        }
                    } label: {
                        Label("افتح بإعلان قصير", systemImage: "play.rectangle.fill")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(palette.mintSurface))
                            .foregroundStyle(palette.accentGold)
                    }
                    .buttonStyle(.plain)

                    Button {
                        showPaywall = true
                    } label: {
                        Text("مدار برو (بلا إعلانات)")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(palette.accentGold))
                            .foregroundStyle(palette.onAccent)
                    }
                    .buttonStyle(.plain)
                }

                if let adMsg = adManager.lastStatusMessage {
                    Text(adMsg)
                        .font(.caption2)
                        .foregroundStyle(palette.accentBlue)
                }
            }
            .madarCard(palette, cornerRadius: 20)
        }
    }

    // MARK: - One-Tap Dynamic Presets
    private var presetsStripCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("خلطات جاهزة بنقرة واحدة")
                .font(.subheadline.bold())
                .foregroundStyle(palette.textPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(mixer.presets) { preset in
                        let presetLocked = !preset.isFree && !subscriptionManager.isPro
                        Button {
                            if presetLocked {
                                if let firstLocked = preset.volumes.keys
                                    .compactMap({ id in mixer.tracks.first(where: { $0.id == id && !$0.isFree }) })
                                    .first {
                                    mixer.startPreview(for: firstLocked, isPro: subscriptionManager.isPro)
                                } else {
                                    showPaywall = true
                                }
                            } else {
                                let ok = mixer.applyMix(preset.volumes, isPro: subscriptionManager.isPro)
                                if !ok { showPaywall = true }
                            }
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            HStack(spacing: 5) {
                                if presetLocked {
                                    Image(systemName: "lock.fill")
                                        .font(.caption2)
                                        .foregroundStyle(palette.accentBlue)
                                }
                                Text(preset.name)
                                    .font(.caption.bold())
                            }
                            .padding(.horizontal, 13)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(palette.surface))
                            .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))
                            .foregroundStyle(palette.textPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Dynamic Category Filter Pills
    private var categoryFilterPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(mixer.categories) { category in
                    let selected = selectedCategoryId == category.id
                    let count = mixer.tracks(in: category.id).count
                    Button {
                        selectedCategoryId = category.id
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: category.iconName)
                                .font(.caption2)
                            Text(category.id == "all" ? "\(category.title) (\(count))" : "\(category.title) (\(count))")
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(selected ? palette.accentGold : palette.surface)
                        )
                        .overlay(
                            Capsule().strokeBorder(selected ? palette.accentGold : palette.border, lineWidth: 1)
                        )
                        .foregroundStyle(selected ? palette.onAccent : palette.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Studio Deep Sleep Tracks Grid
    private var tracksGridSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(visibleTracks) { track in
                let tempUnlocked = adManager.isTrackTemporarilyUnlocked(track.id)
                let unlocked = track.isFree || subscriptionManager.isPro || tempUnlocked
                let active = mixer.isTrackActive(track.id)
                let previewing = mixer.isPreviewing(track.id)
                let downloading = mixer.isDownloading(track.id)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        ZStack {
                            Circle()
                                .fill(active ? Color.white.opacity(0.18) : palette.mintSurface)
                                .frame(width: 38, height: 38)
                            if downloading {
                                ProgressView().scaleEffect(0.75)
                            } else {
                                Image(systemName: track.iconName)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(active ? palette.onAccent : palette.accentGold)
                            }
                        }
                        Spacer()
                        if !unlocked {
                            Button {
                                showPaywall = true
                            } label: {
                                HStack(spacing: 3) {
                                    Image(systemName: "lock.fill")
                                    Text("برو")
                                }
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(palette.mintSurface))
                                .foregroundStyle(palette.accentBlue)
                            }
                            .buttonStyle(.plain)
                        } else if active {
                            Text("\(Int(mixer.volume(for: track.id) * 100))%")
                                .font(.caption.bold().monospacedDigit())
                                .foregroundStyle(palette.onAccent)
                        }
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(track.title)
                            .font(.subheadline.bold())
                            .foregroundStyle(active ? palette.onAccent : palette.textPrimary)
                            .lineLimit(1)
                        Text(track.subtitle)
                            .font(.caption2)
                            .foregroundStyle(active ? palette.onAccent.opacity(0.82) : palette.textSecondary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 4)

                    Button {
                        mixer.startPreview(for: track, isPro: subscriptionManager.isPro)
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: previewing ? "stop.fill" : "play.fill")
                                .font(.caption2)
                            Text(downloading ? "جارٍ التنزيل..." : (previewing ? "إيقاف • \(mixer.previewSecondsRemaining)ث" : "معاينة 5ث"))
                                .font(.caption2.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(
                                previewing
                                    ? Color.red.opacity(active ? 0.85 : 0.16)
                                    : (active ? Color.white.opacity(0.18) : palette.mintSurface)
                            )
                        )
                        .foregroundStyle(
                            previewing
                                ? (active ? Color.white : Color.red)
                                : (active ? palette.onAccent : palette.accentGold)
                        )
                    }
                    .buttonStyle(.plain)

                    if previewing {
                        ProgressView(value: mixer.previewProgress)
                            .tint(active ? palette.onAccent : palette.accentGold)
                            .scaleEffect(x: 1, y: 0.75, anchor: .center)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 162, alignment: .topLeading)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(active ? palette.accentGold : palette.surface)
                        .shadow(color: palette.cardShadow, radius: 10, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(previewing ? palette.accentBlue : palette.border, lineWidth: previewing ? 2 : 1)
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    if unlocked {
                        let ok = mixer.toggleTrack(track, isPro: subscriptionManager.isPro || tempUnlocked)
                        if !ok && !subscriptionManager.isPro { showPaywall = true }
                        CoreHapticsEngine.shared.playLightTap()
                    } else {
                        mixer.startPreview(for: track, isPro: subscriptionManager.isPro)
                        CoreHapticsEngine.shared.playLightTap()
                    }
                }
            }
        }
    }

    // MARK: - Saved Mixes
    @ViewBuilder
    private var savedMixesSection: some View {
        if !savedMixes.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("خلطاتك المحفوظة")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                ForEach(savedMixes) { mix in
                    HStack {
                        Button {
                            _ = mixer.applyMix(mix.decodedVolumes(), isPro: subscriptionManager.isPro)
                            CoreHapticsEngine.shared.playSuccessTap()
                        } label: {
                            Label(mix.name, systemImage: "play.circle.fill")
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentBlue)
                        }
                        Spacer()
                        Button {
                            modelContext.delete(mix)
                        } label: {
                            Image(systemName: "trash")
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                        }
                    }
                }
            }
            .madarCard(palette)
        }
    }

    // MARK: - Primary Full-Width Swiss Pill CTA
    private var primarySleepSessionCTA: some View {
        Button {
            if mixer.isPlayingAny {
                mixer.stopAll()
                CoreHapticsEngine.shared.playLightTap()
            } else {
                _ = mixer.applyMix(["rain_on_window": 0.55, "ocean": 0.45], isPro: subscriptionManager.isPro)
                if mixer.sleepTimerMinutesRemaining == nil {
                    mixer.setSleepTimer(minutes: 30)
                }
                CoreHapticsEngine.shared.playSuccessTap()
            }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(mixer.isPlayingAny ? "إيقاف جلسة النوم النشطة" : "ابدأ جلسة النوم العميق")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text(mixer.isPlayingAny
                         ? "جاري التشغيل في الخلفية: \(mixer.activeSummaryLabel)"
                         : "تعمل في الخلفية مع مؤقت إيقاف تلقائي 30 دقيقة")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.80))
                        .lineLimit(1)
                }
                Spacer()
                MadarCircularArrowBadge(
                    background: .white,
                    foreground: Color(red: 0.031, green: 0.184, blue: 0.231),
                    size: 40,
                    symbol: mixer.isPlayingAny ? "stop.fill" : "arrow.left"
                )
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                Capsule(style: .continuous)
                    .fill(palette.heroGradient)
                    .shadow(color: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.24), radius: 14, x: 0, y: 6)
            )
        }
        .buttonStyle(.plain)
    }

    private func cycleSleepTimer() {
        let current = mixer.sleepTimerMinutesRemaining
        let next: Int?
        switch current {
        case nil: next = 15
        case 15: next = 30
        case 30: next = 45
        case 45: next = 60
        default: next = nil
        }
        mixer.setSleepTimer(minutes: next)
        CoreHapticsEngine.shared.playLightTap()
    }
}
