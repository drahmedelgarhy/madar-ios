import SwiftData
import SwiftUI

struct SleepMixerView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(SleepSoundMixerEngine.self) private var mixer
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \SavedSoundMix.createdAt, order: .reverse) private var savedMixes: [SavedSoundMix]

    @State private var showPaywall = false
    @State private var newMixName = ""
    @State private var showSavePrompt = false

    private var palette: MadarPalette { themeManager.palette }
    private let timers = [15, 30, 45, 60]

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
                    Text("اختر صوتاً أو أكثر بالأسفل لدمج بيئة نوم طبيعية مخصصة تعمل حتى مع قفل الشاشة.")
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

            // One-tap Presets
            VStack(alignment: .leading, spacing: 10) {
                Text("خلطات جاهزة بنقرة واحدة")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SleepSoundTrack.presets, id: \.name) { preset in
                            Button {
                                let ok = mixer.applyMix(preset.volumes, isPro: subscriptionManager.isPro)
                                if !ok { showPaywall = true }
                                CoreHapticsEngine.shared.playLightTap()
                            } label: {
                                Text(preset.name)
                                    .font(.caption.bold())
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

            // 8 Natural Real Audio Tracks Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(SleepSoundTrack.library) { track in
                    let unlocked = track.isFree || subscriptionManager.isPro
                    let active = mixer.isTrackActive(track.id)

                    Button {
                        if unlocked {
                            let ok = mixer.toggleTrack(track, isPro: subscriptionManager.isPro)
                            if !ok && !subscriptionManager.isPro { showPaywall = true }
                            CoreHapticsEngine.shared.playLightTap()
                        } else {
                            showPaywall = true
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: track.iconName)
                                    .font(.title2)
                                    .foregroundStyle(active ? Color.black : palette.accentGold)
                                Spacer()
                                if !unlocked {
                                    Image(systemName: "lock.fill")
                                        .font(.caption)
                                        .foregroundStyle(palette.textSecondary)
                                } else if active {
                                    Text("\(Int(mixer.volume(for: track.id) * 100))%")
                                        .font(.caption.bold())
                                        .foregroundStyle(Color.black)
                                }
                            }
                            Text(track.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(active ? Color.black : palette.textPrimary)
                            Text(track.subtitle)
                                .font(.caption2)
                                .foregroundStyle(active ? Color.black.opacity(0.75) : palette.textSecondary)
                                .lineLimit(2)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(active ? palette.accentGold : palette.surface)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(palette.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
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
