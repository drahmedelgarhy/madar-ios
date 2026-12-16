import AVFoundation
import SwiftUI

struct PersonalDailyGuideCard: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(DailyFeedService.self) private var dailyFeed

    @State private var activeSignSlug: String = ""
    @State private var selectedAspect: GuideAspect = .summary
    @State private var isSpeaking = false
    @State private var synthesizer = AVSpeechSynthesizer()

    private var palette: MadarPalette { themeManager.palette }

    enum GuideAspect: String, CaseIterable, Identifiable {
        case summary = "نظرة اليوم"
        case work = "العمل"
        case relationships = "التواصل"
        case finance = "المال"
        case wellness = "العافية"
        var id: String { rawValue }
    }

    private var resolvedSlug: String {
        activeSignSlug.isEmpty ? userProfile.selectedSignSlug : activeSignSlug
    }

    private var activeGuide: MadarDailyGuideItem? {
        dailyFeed.guide(for: resolvedSlug)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Label("دليلك الشخصي اليومي", systemImage: "compass.drawing")
                        .font(.headline)
                        .foregroundStyle(palette.accentGold)
                    if let day = dailyFeed.currentDay {
                        Text("\(day.dateArabic) • \(dailyFeed.lastSyncStatus)")
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                    }
                }
                Spacer()
                Button {
                    Task { await dailyFeed.refresh() }
                } label: {
                    if dailyFeed.isRefreshing {
                        ProgressView().tint(palette.accentGold)
                    } else {
                        Image(systemName: "arrow.clockwise")
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.accentGold)
                    }
                }
                .buttonStyle(.plain)
            }

            // 12 Cultural Profile Pill Switcher
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MadarEncyclopediaStore.allSignOptions) { item in
                        let selected = resolvedSlug == item.slug
                        Button {
                            activeSignSlug = item.slug
                            CoreHapticsEngine.shared.playLightTap()
                        } label: {
                            Text(item.nameAr)
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    Capsule().fill(selected ? palette.accentGold : palette.surfaceElevated)
                                )
                                .foregroundStyle(selected ? Color.black : palette.textPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let guide = activeGuide {
                HStack(spacing: 10) {
                    kpiRing(title: "الطاقة", score: guide.energyScore)
                    kpiRing(title: "التركيز", score: guide.focusScore)
                    kpiRing(title: "الهدوء", score: guide.calmScore)
                }

                Text(guide.headlineAr)
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GuideAspect.allCases) { asp in
                            Button {
                                selectedAspect = asp
                            } label: {
                                Text(asp.rawValue)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(selectedAspect == asp ? palette.accentBlue : palette.surfaceElevated)
                                    )
                                    .foregroundStyle(selectedAspect == asp ? Color.white : palette.textSecondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text(aspectText(for: guide))
                    .font(.subheadline)
                    .foregroundStyle(palette.textPrimary)
                    .lineSpacing(5)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))

                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(palette.accentGold)
                    Text(guide.goldenTipAr)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                }

                Button {
                    toggleSpeak(guide: guide)
                } label: {
                    Label(isSpeaking ? "إيقاف القراءة" : "استماع لدليلك اليومي", systemImage: isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                        .foregroundStyle(palette.accentGold)
                }
                .buttonStyle(.plain)
            } else {
                Text("جارٍ تحميل دليلك اليومي...")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
            }
        }
        .madarCard(palette)
        .onAppear {
            if activeSignSlug.isEmpty {
                activeSignSlug = userProfile.selectedSignSlug
            }
        }
        .onChange(of: userProfile.selectedSignSlug) { _, newValue in
            activeSignSlug = newValue
        }
        .onDisappear {
            if synthesizer.isSpeaking {
                synthesizer.stopSpeaking(at: .immediate)
                isSpeaking = false
            }
        }
    }

    private func kpiRing(title: String, score: Int) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .stroke(palette.surfaceElevated, lineWidth: 5)
                Circle()
                    .trim(from: 0, to: CGFloat(min(max(score, 0), 100)) / 100.0)
                    .stroke(palette.accentGold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(score)%")
                    .font(.caption2.bold().monospacedDigit())
                    .foregroundStyle(palette.textPrimary)
            }
            .frame(width: 48, height: 48)
            Text(title)
                .font(.caption2)
                .foregroundStyle(palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated.opacity(0.6)))
    }

    private func aspectText(for guide: MadarDailyGuideItem) -> String {
        switch selectedAspect {
        case .summary: return guide.summaryAr
        case .work: return guide.workAdviceAr
        case .relationships: return guide.relationshipAdviceAr
        case .finance: return guide.financeAdviceAr
        case .wellness: return guide.wellnessAdviceAr
        }
    }

    private func toggleSpeak(guide: MadarDailyGuideItem) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
            return
        }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)

        let fullSpeech = "\(guide.archetypeLabelAr). \(guide.headlineAr). \(aspectText(for: guide)). نصيحة اليوم: \(guide.goldenTipAr)"
        let utterance = AVSpeechUtterance(string: fullSpeech)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA") ?? AVSpeechSynthesisVoice(language: "ar-EG")
        utterance.rate = 0.48
        synthesizer.speak(utterance)
        isSpeaking = true
    }
}
