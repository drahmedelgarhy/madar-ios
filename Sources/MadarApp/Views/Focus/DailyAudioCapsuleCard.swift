import AVFoundation
import SwiftData
import SwiftUI

struct DailyAudioCapsuleCard: View {
    @Environment(ThemeManager.self) private var themeManager
    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @Query(sort: \DailyPriority.createdAt, order: .forward) private var allPriorities: [DailyPriority]

    @State private var isSpeaking = false
    @State private var synthesizer = AVSpeechSynthesizer()

    private var palette: MadarPalette { themeManager.palette }

    private var scriptText: String {
        let todayKey = DailyPriority.dayKeyString(for: Date())
        let pending = allPriorities.filter { $0.dayKey == todayKey && !$0.isCompleted }
        let topLine = pending.first?.title ?? "ترتيب أهم مهمة واحدة لهذا اليوم"
        let moodLine = moods.first?.moodLabel ?? "التوازن والوضوح"
        let tip = MadarSeedContent.todayAffirmation()
        return """
        أهلاً بك في كبسولة مدار اليومية. حالتك المسجلة هي: \(moodLine). \
        أهم أولوية تستحق تركيزك الآن هي: \(topLine). \
        ابدأ بخمس وعشرين دقيقة من التركيز الهادئ دون تشتيت. \
        تذكّر: \(tip)
        """
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("كبسولة الصوت اليومية (دقيقة واحدة)", systemImage: "waveform.circle.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Spacer()
            }

            Text("ملخص صوتي ذكي يُقرأ بصوت عربي هادئ ليناسب بداية يومك أثناء القهوة أو الطريق.")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            Text(scriptText)
                .font(.body)
                .foregroundStyle(palette.textPrimary)
                .lineSpacing(6)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))

            Button {
                toggleSpeech()
            } label: {
                Label(isSpeaking ? "إيقاف القراءة الصوتية" : "استماع للكبسولة الآن", systemImage: isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.accentGold))
                    .foregroundStyle(Color.black)
            }
        }
        .madarCard(palette)
        .onDisappear {
            if synthesizer.isSpeaking {
                synthesizer.stopSpeaking(at: .immediate)
                isSpeaking = false
            }
        }
    }

    private func toggleSpeech() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
            return
        }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)

        let utterance = AVSpeechUtterance(string: scriptText)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA") ?? AVSpeechSynthesisVoice(language: "ar-EG")
        utterance.rate = 0.48
        synthesizer.speak(utterance)
        isSpeaking = true
    }
}
