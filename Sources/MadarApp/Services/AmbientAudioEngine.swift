import AVFoundation
import Foundation

struct SoundscapeTrack: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let fileName: String
    let isFree: Bool

    static let library: [SoundscapeTrack] = [
        SoundscapeTrack(id: "rain", title: "مطر هادئ", subtitle: "إيقاع ناعم للتركيز العميق", iconName: "cloud.rain.fill", fileName: "rain", isFree: true),
        SoundscapeTrack(id: "ocean", title: "أمواج البحر", subtitle: "مدّ وجزر متوازن للاسترخاء", iconName: "water.waves", fileName: "ocean", isFree: true),
        SoundscapeTrack(id: "night_breeze", title: "نسيم الليل", subtitle: "هواء ليلي هادئ للقراءة والنوم", iconName: "wind", fileName: "night_breeze", isFree: false),
        SoundscapeTrack(id: "fireplace", title: "دفء المدفأة", subtitle: "خلفية دافئة لجلسات التأمل", iconName: "flame.fill", fileName: "fireplace", isFree: false),
        SoundscapeTrack(id: "warm_focus", title: "نغمة التركيز الدافئة", subtitle: "رنين هادئ للدراسة والعمل", iconName: "waveform", fileName: "warm_focus", isFree: false),
        SoundscapeTrack(id: "forest_dawn", title: "فجر الطبيعة", subtitle: "أجواء صباحية صافية للبدايات", iconName: "leaf.fill", fileName: "forest_dawn", isFree: false)
    ]
}

@Observable
@MainActor
final class AmbientAudioEngine {
    var activeTrack: SoundscapeTrack?
    var isPlaying: Bool = false
    var volume: Float = 0.72 {
        didSet { player?.volume = volume }
    }
    var sleepTimerMinutesRemaining: Int?
    var lastError: String?

    private var player: AVAudioPlayer?
    private var sleepTimerTask: Task<Void, Never>?

    func toggle(track: SoundscapeTrack) {
        if activeTrack == track, isPlaying {
            stop()
            return
        }
        play(track: track)
    }

    func play(track: SoundscapeTrack) {
        lastError = nil
        configureAudioSession()

        guard let url = resolveAudioURL(fileName: track.fileName) else {
            lastError = "لم يتم العثور على الملف الصوتي داخل الحزمة."
            return
        }

        do {
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            newPlayer.numberOfLoops = -1
            newPlayer.volume = volume
            newPlayer.prepareToPlay()
            newPlayer.play()
            self.player = newPlayer
            self.activeTrack = track
            self.isPlaying = true
        } catch {
            lastError = "تعذر تشغيل الصوت: \(error.localizedDescription)"
        }
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
        cancelSleepTimer()
    }

    func setSleepTimer(minutes: Int?) {
        cancelSleepTimer()
        guard let minutes, minutes > 0 else { return }
        sleepTimerMinutesRemaining = minutes
        sleepTimerTask = Task { [weak self] in
            var remaining = minutes
            while remaining > 0 {
                try? await Task.sleep(for: .seconds(60))
                guard !Task.isCancelled else { return }
                remaining -= 1
                self?.sleepTimerMinutesRemaining = remaining > 0 ? remaining : nil
            }
            if !Task.isCancelled {
                self?.stop()
            }
        }
    }

    func cancelSleepTimer() {
        sleepTimerTask?.cancel()
        sleepTimerTask = nil
        sleepTimerMinutesRemaining = nil
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func resolveAudioURL(fileName: String) -> URL? {
        for ext in ["m4a", "wav"] {
            if let url = Bundle.main.url(forResource: fileName, withExtension: ext, subdirectory: "Sounds") {
                return url
            }
            if let url = Bundle.main.url(forResource: fileName, withExtension: ext) {
                return url
            }
        }
        return nil
    }
}
