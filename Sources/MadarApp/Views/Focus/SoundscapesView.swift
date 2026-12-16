import SwiftUI

struct SoundscapesView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(AmbientAudioEngine.self) private var audioEngine
    @Environment(SubscriptionManager.self) private var subscriptionManager

    @State private var showPaywall = false

    private var palette: MadarPalette { themeManager.palette }
    private let timerPresets = [15, 30, 45, 60]

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("الأصوات المحيطة في الخلفية", systemImage: "headphones")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    Spacer()
                    if audioEngine.isPlaying {
                        Button("إيقاف") {
                            audioEngine.stop()
                        }
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentGold)
                    }
                }
                Text("تعمل الأصوات باستمرار حتى عند قفل الشاشة، مع مؤقت إيقاف تلقائي.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                HStack(spacing: 10) {
                    Image(systemName: "speaker.wave.1.fill")
                        .foregroundStyle(palette.textSecondary)
                    Slider(
                        value: Binding(
                            get: { Double(audioEngine.volume) },
                            set: { audioEngine.volume = Float($0) }
                        ),
                        in: 0.05...1.0
                    )
                    .tint(palette.accentGold)
                    Image(systemName: "speaker.wave.3.fill")
                        .foregroundStyle(palette.accentGold)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Text("مؤقت الإيقاف:")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                        ForEach(timerPresets, id: \.self) { mins in
                            Button("\(mins) د") {
                                audioEngine.setSleepTimer(minutes: mins)
                                CoreHapticsEngine.shared.playLightTap()
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(audioEngine.sleepTimerMinutesRemaining == mins ? palette.accentGold : palette.surfaceElevated)
                            )
                            .foregroundStyle(audioEngine.sleepTimerMinutesRemaining == mins ? Color.black : palette.textPrimary)
                        }
                    }
                }

                if let remaining = audioEngine.sleepTimerMinutesRemaining {
                    Text("سيتوقف الصوت تلقائياً بعد \(remaining) دقيقة")
                        .font(.caption2)
                        .foregroundStyle(palette.accentGold)
                }

                if let err = audioEngine.lastError {
                    Text(err)
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
            .madarCard(palette)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(SoundscapeTrack.library) { track in
                    let unlocked = track.isFree || subscriptionManager.isPro
                    let isActive = audioEngine.activeTrack == track && audioEngine.isPlaying

                    Button {
                        if unlocked {
                            audioEngine.toggle(track: track)
                            CoreHapticsEngine.shared.playLightTap()
                        } else {
                            showPaywall = true
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: track.iconName)
                                    .font(.title2)
                                    .foregroundStyle(isActive ? Color.black : palette.accentGold)
                                Spacer()
                                if !unlocked {
                                    Image(systemName: "lock.fill")
                                        .font(.caption)
                                        .foregroundStyle(palette.textSecondary)
                                } else if isActive {
                                    Image(systemName: "pause.circle.fill")
                                        .foregroundStyle(Color.black)
                                }
                            }
                            Text(track.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(isActive ? Color.black : palette.textPrimary)
                            Text(track.subtitle)
                                .font(.caption2)
                                .foregroundStyle(isActive ? Color.black.opacity(0.75) : palette.textSecondary)
                                .lineLimit(2)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(isActive ? palette.accentGold : palette.surface)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(palette.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            MadarProPaywallView()
        }
    }
}
