import AVFoundation
import Foundation

struct SleepSoundTrack: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let fileName: String
    let isFree: Bool

    static let library: [SleepSoundTrack] = [
        SleepSoundTrack(id: "rain", title: "مطر هادئ", subtitle: "تسجيل مطر طبيعي متواصل", iconName: "cloud.rain.fill", fileName: "rain", isFree: true),
        SleepSoundTrack(id: "ocean", title: "أمواج البحر", subtitle: "مدّ وجزر هادئ للشاطئ", iconName: "water.waves", fileName: "ocean", isFree: true),
        SleepSoundTrack(id: "fan", title: "صوت المروحة", subtitle: "همهمة ناعمة وثابتة للنوم", iconName: "fan.fill", fileName: "fan", isFree: true),
        SleepSoundTrack(id: "train", title: "صوت القطار", subtitle: "إيقاع رحلة السكة الليلية", iconName: "tram.fill", fileName: "train", isFree: false),
        SleepSoundTrack(id: "ship_engine", title: "محرك السفينة", subtitle: "رنين عميق وسط البحر", iconName: "ferry.fill", fileName: "ship_engine", isFree: false),
        SleepSoundTrack(id: "fireplace", title: "نار المدفأة", subtitle: "دفء الحطب وفرقعة هادئة", iconName: "flame.fill", fileName: "fireplace", isFree: false),
        SleepSoundTrack(id: "white_noise", title: "الضوضاء البيضاء", subtitle: "عزل ناعم للضجيج الخارجي", iconName: "waveform", fileName: "white_noise", isFree: false),
        SleepSoundTrack(id: "pink_noise", title: "الضوضاء الوردية", subtitle: "ترددات دافئة للنوم العميق", iconName: "waveform.path", fileName: "pink_noise", isFree: false)
    ]

    static let presets: [(name: String, volumes: [String: Float])] = [
        ("ليلة مطر وبحر", ["rain": 0.55, "ocean": 0.45]),
        ("هدوء المروحة والمطر", ["fan": 0.60, "rain": 0.40]),
        ("رحلة قطار ليلية", ["train": 0.65, "rain": 0.35]),
        ("هدوء السفينة", ["ship_engine": 0.60, "ocean": 0.40]),
        ("دفء المدفأة", ["fireplace": 0.65, "rain": 0.30])
    ]
}

@Observable
@MainActor
final class SleepSoundMixerEngine {
    static let freeMaxLayers = 2

    var activeVolumes: [String: Float] = [:]
    var sleepTimerMinutesRemaining: Int?
    var lastError: String?

    @ObservationIgnored private var players: [String: AVAudioPlayer] = [:]
    @ObservationIgnored private var sleepTimerTask: Task<Void, Never>?

    var isPlayingAny: Bool {
        !activeVolumes.isEmpty
    }

    var activeSummaryLabel: String {
        guard !activeVolumes.isEmpty else { return "جاهز للتشغيل" }
        let titles = SleepSoundTrack.library
            .filter { activeVolumes[$0.id] != nil }
            .map(\.title)
        return titles.joined(separator: " + ")
    }

    func isTrackActive(_ trackID: String) -> Bool {
        activeVolumes[trackID] != nil
    }

    func volume(for trackID: String) -> Float {
        activeVolumes[trackID] ?? 0.6
    }

    func toggleTrack(_ track: SleepSoundTrack, isPro: Bool) -> Bool {
        if isTrackActive(track.id) {
            removeTrack(track.id)
            return true
        }
        if !track.isFree && !isPro {
            return false
        }
        if !isPro && activeVolumes.count >= Self.freeMaxLayers {
            lastError = "الباقة المجانية تسمح بدمج صوتين معاً. قم بالترقية إلى مدار برو لدمج غير محدود."
            return false
        }
        startTrack(track, volume: 0.62)
        return true
    }

    func setVolume(for trackID: String, volume: Float) {
        let clamped = max(0.05, min(1.0, volume))
        activeVolumes[trackID] = clamped
        players[trackID]?.volume = clamped
    }

    func applyMix(_ volumes: [String: Float], isPro: Bool) -> Bool {
        stopAll()
        var startedAny = false
        for (trackID, vol) in volumes {
            guard let track = SleepSoundTrack.library.first(where: { $0.id == trackID }) else { continue }
            if !track.isFree && !isPro { continue }
            if !isPro && activeVolumes.count >= Self.freeMaxLayers { break }
            startTrack(track, volume: max(0.1, min(1.0, vol)))
            startedAny = true
        }
        return startedAny
    }

    func stopAll() {
        for (_, player) in players {
            player.stop()
        }
        players.removeAll()
        activeVolumes.removeAll()
        cancelSleepTimer()
        lastError = nil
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
                self?.fadeOutAndStop()
            }
        }
    }

    func cancelSleepTimer() {
        sleepTimerTask?.cancel()
        sleepTimerTask = nil
        sleepTimerMinutesRemaining = nil
    }

    func encodedActiveVolumesJSON() -> String {
        guard let data = try? JSONEncoder().encode(activeVolumes),
              let str = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return str
    }

    private func startTrack(_ track: SleepSoundTrack, volume: Float) {
        lastError = nil
        configureAudioSession()

        guard let url = resolveAudioURL(fileName: track.fileName) else {
            lastError = "تعذر العثور على ملف الصوت \(track.title)."
            return
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = volume
            player.prepareToPlay()
            player.play()
            players[track.id] = player
            activeVolumes[track.id] = volume
        } catch {
            lastError = "تعذر تشغيل \(track.title): \(error.localizedDescription)"
        }
    }

    private func removeTrack(_ trackID: String) {
        players[trackID]?.stop()
        players.removeValue(forKey: trackID)
        activeVolumes.removeValue(forKey: trackID)
        if activeVolumes.isEmpty {
            cancelSleepTimer()
        }
    }

    private func fadeOutAndStop() {
        Task { [weak self] in
            guard let self else { return }
            let steps = 10
            for i in 1...steps {
                let factor = Float(steps - i) / Float(steps)
                for (id, player) in self.players {
                    let baseVol = self.activeVolumes[id] ?? 0.5
                    player.volume = baseVol * factor
                }
                try? await Task.sleep(for: .milliseconds(250))
            }
            self.stopAll()
        }
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    private func resolveAudioURL(fileName: String) -> URL? {
        for ext in ["m4a", "wav", "mp3"] {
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
