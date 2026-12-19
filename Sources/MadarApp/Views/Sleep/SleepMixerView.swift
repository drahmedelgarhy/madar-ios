import SwiftData
import SwiftUI

struct SleepMixerView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(SleepSoundMixerEngine.self) private var mixer
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \SavedSoundMix.createdAt, order: .reverse) private var savedMixes: [SavedSoundMix]

    @State private var selectedCategory: SleepSoundCategory = .all
    @State private var showPaywall = false
    @State private var newMixName = ""
    @State private var showSavePrompt = false

    private var palette: MadarPalette { themeManager.palette }
    private let timers = [15, 30, 45, 60]

    private var visibleTracks: [SleepSoundTrack] {
        SleepSoundTrack.tracks(in: selectedCategory)
    }

    var body: some View {
        VStack(spacing: 16) {
            // Active Live Mixer Console
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("الخلاط النشط (Live Mixer)", systemImage: "slider.vertical.3")
                        .font(.headline)
                        .foregroundStyle(palette.accentGold)
                    Spacer()
                    if mixer.isPlayingAny {
                        Button("إيقاف الكل") {
                            mixer.stopAll()
                        }
                        .font(.caption.bold())
                        .foregroundStyle(.red)
                    }
                }

                if mixer.activeVolumes.isEmpty {
                    Text("مكتبة من \(SleepSoundTrack.library.count) صوتاً للنوم العميق. يمكنك معاينة أي صوت لمدة 5 ثوانٍ مجاناً قبل اختياره أو دمجه مع أصوات أخرى.")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                } else {
                    ForEach(SleepSoundTrack.library.filter { mixer.isTrackActive($0.id) }) { track in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Label(track.title, systemImage: track.iconName)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(palette.textPrimary)
                                Spacer()
                                Text("\(Int(mixer.volume(for: track.id) * 100))%")
                                    .font(.caption.bold().monospacedDigit())
                                    .foregroundStyle(palette.accentGold)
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

                    HStack(spacing: 8) {
                        Button {
                            if subscriptionManager.isPro {
                                showSavePrompt = true
                            } else {
                                showPaywall = true
                            }
                        } label: {
                            Label("حفظ هذه الخلطة", systemImage: "bookmark.fill")
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(palette.surfaceElevated))
                                .foregroundStyle(palette.accentGold)
                        }
                        Spacer()
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Text("مؤقت النوم:")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                        ForEach(timers, id: \.self) { mins in
                            Button("\(mins) د") {
                                mixer.setSleepTimer(minutes: mins)
                                CoreHapticsEngine.shared.playLightTap()
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(mixer.sleepTimerMinutesRemaining == mins ? palette.accentGold : palette.surfaceElevated)
                            )
                            .foregroundStyle(mixer.sleepTimerMinutesRemaining == mins ? Color.black : palette.textPrimary)
                        }
                    }
                }

                if let remaining = mixer.sleepTimerMinutesRemaining {
                    Text("سيتلاشى الصوت تدريجياً بعد \(remaining) دقيقة")
                        .font(.caption2)
                        .foregroundStyle(palette.accentGold)
                }

                if let err = mixer.lastError {
                    Text(err)
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }
            .madarCard(palette)

            // Live 5-Second Preview Status & Non-Intrusive Pro Upgrade Nudge
            if let previewTrack = mixer.previewingTrack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundStyle(palette.accentGold)
                        Text("جاري معاينة \(previewTrack.title) • تتوقف تلقائياً خلال \(mixer.previewSecondsRemaining) ث")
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
                .madarCard(palette)
            }

            if let lockedTrack = mixer.lastPreviewedLockedTrack, !subscriptionManager.isPro {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("أعجبك صوت \(lockedTrack.title)؟")
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.textPrimary)
                        Text("افتح مكتبة الـ \(SleepSoundTrack.library.count) صوتاً بدون توقف مع دمج غير محدود.")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                    }
                    Spacer()
                    Button {
                        showPaywall = true
                    } label: {
                        Text("افتح مدار برو")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(palette.accentGold))
                            .foregroundStyle(Color.black)
                    }
                    .buttonStyle(.plain)
                }
                .madarCard(palette)
            }

            // One-tap Presets
            VStack(alignment: .leading, spacing: 10) {
                Text("خلطات جاهزة بنقرة واحدة")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SleepSoundTrack.presets) { preset in
                            let presetLocked = !preset.isFree && !subscriptionManager.isPro
                            Button {
                                if presetLocked {
                                    if let firstLocked = preset.volumes.keys
                                        .compactMap({ id in SleepSoundTrack.library.first(where: { $0.id == id && !$0.isFree }) })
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
                                            .foregroundStyle(palette.accentGold)
                                    }
                                    Text(preset.name)
                                        .font(.caption.bold())
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(Capsule().fill(palette.surfaceElevated))
                                .foregroundStyle(palette.textPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .madarCard(palette)

            // Category Filter Pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(SleepSoundCategory.allCases) { category in
                        let selected = selectedCategory == category
                        let count = SleepSoundTrack.tracks(in: category).count
                        Button {
                            selectedCategory = category
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: category.iconName)
                                    .font(.caption2)
                                Text(category == .all ? "\(category.rawValue) (\(count))" : category.rawValue)
                                    .font(.caption.bold())
                            }
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(selected ? palette.accentGold : palette.surfaceElevated)
                            )
                            .overlay(
                                Capsule().strokeBorder(selected ? palette.accentGold : palette.border, lineWidth: 1)
                            )
                            .foregroundStyle(selected ? Color.black : palette.textPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }

            // 20 Deep-Sleep Tracks Grid with 5-Second Auto-Stop Preview
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(visibleTracks) { track in
                    let unlocked = track.isFree || subscriptionManager.isPro
                    let active = mixer.isTrackActive(track.id)
                    let previewing = mixer.isPreviewing(track.id)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: track.iconName)
                                .font(.title2)
                                .foregroundStyle(active ? Color.black : palette.accentGold)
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
                                    .background(Capsule().fill(palette.surfaceElevated))
                                    .foregroundStyle(palette.accentGold)
                                }
                                .buttonStyle(.plain)
                            } else if active {
                                Text("\(Int(mixer.volume(for: track.id) * 100))%")
                                    .font(.caption.bold().monospacedDigit())
                                    .foregroundStyle(Color.black)
                            }
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(track.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(active ? Color.black : palette.textPrimary)
                                .lineLimit(1)
                            Text(track.subtitle)
                                .font(.caption2)
                                .foregroundStyle(active ? Color.black.opacity(0.75) : palette.textSecondary)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 4)

                        // Dedicated 5-second Preview Button
                        Button {
                            mixer.startPreview(for: track, isPro: subscriptionManager.isPro)
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: previewing ? "stop.fill" : "play.fill")
                                    .font(.caption2)
                                Text(previewing ? "إيقاف • \(mixer.previewSecondsRemaining)ث" : "معاينة 5ث")
                                    .font(.caption2.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(
                                    previewing
                                        ? Color.red.opacity(active ? 0.85 : 0.22)
                                        : (active ? Color.black.opacity(0.14) : palette.surfaceElevated)
                                )
                            )
                            .foregroundStyle(
                                previewing
                                    ? (active ? Color.white : Color.red)
                                    : (active ? Color.black : palette.accentGold)
                            )
                        }
                        .buttonStyle(.plain)

                        if previewing {
                            ProgressView(value: mixer.previewProgress)
                                .tint(active ? Color.black : palette.accentGold)
                                .scaleEffect(x: 1, y: 0.75, anchor: .center)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 158, alignment: .topLeading)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(active ? palette.accentGold : palette.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(previewing ? palette.accentGold : palette.border, lineWidth: previewing ? 2 : 1)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if unlocked {
                            let ok = mixer.toggleTrack(track, isPro: subscriptionManager.isPro)
                            if !ok && !subscriptionManager.isPro { showPaywall = true }
                            CoreHapticsEngine.shared.playLightTap()
                        } else {
                            // Play a free 5-second preview instead of blocking immediately with the paywall.
                            mixer.startPreview(for: track, isPro: subscriptionManager.isPro)
                            CoreHapticsEngine.shared.playLightTap()
                        }
                    }
                }
            }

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
                                    .foregroundStyle(palette.accentGold)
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
}
