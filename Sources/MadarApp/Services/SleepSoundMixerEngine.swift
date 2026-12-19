import AVFoundation
import Foundation

enum SleepSoundCategory: String, CaseIterable, Identifiable {
    case all = "الكل"
    case nature = "الطبيعة والليل"
    case home = "المنزل والدفء"
    case travel = "السفر والمحركات"
    case noise = "ضوضاء النوم"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .nature: return "moon.stars.fill"
        case .home: return "house.fill"
        case .travel: return "airplane"
        case .noise: return "waveform"
        }
    }
}

struct SleepSoundTrack: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let fileName: String
    let isFree: Bool
    let category: SleepSoundCategory

    static let library: [SleepSoundTrack] = [
        // الطبيعة والليل (Nature & Night)
        SleepSoundTrack(
            id: "rain",
            title: "مطر هادئ",
            subtitle: "تسجيل مطر طبيعي متواصل",
            iconName: "cloud.rain.fill",
            fileName: "rain",
            isFree: true,
            category: .nature
        ),
        SleepSoundTrack(
            id: "ocean",
            title: "أمواج البحر",
            subtitle: "مدّ وجزر دافئ للشاطئ",
            iconName: "water.waves",
            fileName: "ocean",
            isFree: true,
            category: .nature
        ),
        SleepSoundTrack(
            id: "night_crickets",
            title: "صوت الليل",
            subtitle: "سكون ليل صيفي مع صراصير هادئة",
            iconName: "moon.stars.fill",
            fileName: "night_crickets",
            isFree: true,
            category: .nature
        ),
        SleepSoundTrack(
            id: "forest_night",
            title: "صوت الغابة",
            subtitle: "نسيم هادئ بين أوراق الشجر",
            iconName: "leaf.fill",
            fileName: "forest_night",
            isFree: false,
            category: .nature
        ),
        SleepSoundTrack(
            id: "thunderstorm",
            title: "رعد ومطر غزير",
            subtitle: "مطر متواصل مع رعد بعيد مريح",
            iconName: "cloud.bolt.rain.fill",
            fileName: "thunderstorm",
            isFree: false,
            category: .nature
        ),
        SleepSoundTrack(
            id: "stream_water",
            title: "جدول ماء جارٍ",
            subtitle: "خرير ماء عذب متدفق بهدوء",
            iconName: "drop.fill",
            fileName: "stream_water",
            isFree: false,
            category: .nature
        ),

        // المنزل والدفء (Home & Warmth)
        SleepSoundTrack(
            id: "fan",
            title: "صوت المروحة",
            subtitle: "همهمة ناعمة وثابتة للنوم",
            iconName: "fan.fill",
            fileName: "fan",
            isFree: true,
            category: .home
        ),
        SleepSoundTrack(
            id: "manual_washer",
            title: "الغسالة اليدوية",
            subtitle: "دوران متناوب إيقاعي مع همهمة دافئة",
            iconName: "washer.fill",
            fileName: "manual_washer",
            isFree: false,
            category: .home
        ),
        SleepSoundTrack(
            id: "auto_washer",
            title: "الغسالة الأوتوماتيك",
            subtitle: "تدحرج هادئ ومستمر للغسيل العميق",
            iconName: "arrow.triangle.2.circlepath.circle.fill",
            fileName: "auto_washer",
            isFree: false,
            category: .home
        ),
        SleepSoundTrack(
            id: "kerosene_stove",
            title: "بابور الجاز",
            subtitle: "دفء الشعلة المضغوطة المستمر",
            iconName: "flame.circle.fill",
            fileName: "kerosene_stove",
            isFree: false,
            category: .home
        ),
        SleepSoundTrack(
            id: "fireplace",
            title: "نار المدفأة",
            subtitle: "دفء الحطب وفرقعة طبيعية هادئة",
            iconName: "flame.fill",
            fileName: "fireplace",
            isFree: false,
            category: .home
        ),
        SleepSoundTrack(
            id: "ac_hum",
            title: "صوت التكييف",
            subtitle: "نسيم بارد ثابت مع رنين الضاغط",
            iconName: "snowflake",
            fileName: "ac_hum",
            isFree: false,
            category: .home
        ),
        SleepSoundTrack(
            id: "hair_dryer",
            title: "مجفف الشعر الدافئ",
            subtitle: "تدفق هواء متوازن لعزل الضجيج",
            iconName: "wind",
            fileName: "hair_dryer",
            isFree: false,
            category: .home
        ),

        // السفر والمحركات (Travel & Engines)
        SleepSoundTrack(
            id: "train",
            title: "صوت القطار",
            subtitle: "إيقاع رحلة السكة الليلية",
            iconName: "tram.fill",
            fileName: "train",
            isFree: false,
            category: .travel
        ),
        SleepSoundTrack(
            id: "ship_engine",
            title: "محرك السفينة",
            subtitle: "رنين عميق وسط البحر الهادئ",
            iconName: "ferry.fill",
            fileName: "ship_engine",
            isFree: false,
            category: .travel
        ),
        SleepSoundTrack(
            id: "airplane_cabin",
            title: "مقصورة الطائرة",
            subtitle: "هدير رحلة ليلية مستقرة فوق السحاب",
            iconName: "airplane",
            fileName: "airplane_cabin",
            isFree: false,
            category: .travel
        ),
        SleepSoundTrack(
            id: "car_rain",
            title: "سيارة تحت المطر",
            subtitle: "صوت الطريق الدافئ مع مطر على الزجاج",
            iconName: "car.fill",
            fileName: "car_rain",
            isFree: false,
            category: .travel
        ),

        // ضوضاء النوم (Sleep Noise)
        SleepSoundTrack(
            id: "white_noise",
            title: "الضوضاء البيضاء",
            subtitle: "عزل ناعم للضجيج الخارجي",
            iconName: "waveform",
            fileName: "white_noise",
            isFree: false,
            category: .noise
        ),
        SleepSoundTrack(
            id: "pink_noise",
            title: "الضوضاء الوردية",
            subtitle: "ترددات متوازنة للنوم العميق",
            iconName: "waveform.path",
            fileName: "pink_noise",
            isFree: false,
            category: .noise
        ),
        SleepSoundTrack(
            id: "brown_noise",
            title: "الضوضاء البنية",
            subtitle: "عمق صوتي فائق لهدوء الأعصاب",
            iconName: "speaker.wave.3.fill",
            fileName: "brown_noise",
            isFree: false,
            category: .noise
        )
    ]

    struct Preset: Identifiable {
        let name: String
        let volumes: [String: Float]
        let isFree: Bool

        var id: String { name }
    }

    static let presets: [Preset] = [
        Preset(name: "ليلة مطر وبحر", volumes: ["rain": 0.55, "ocean": 0.45], isFree: true),
        Preset(name: "سكون الليل والمروحة", volumes: ["night_crickets": 0.55, "fan": 0.45], isFree: true),
        Preset(name: "دفء بابور الجاز والمطر", volumes: ["kerosene_stove": 0.60, "rain": 0.40], isFree: false),
        Preset(name: "هدوء الغسالة والمطر", volumes: ["auto_washer": 0.60, "rain": 0.35], isFree: false),
        Preset(name: "نوم الغابة والليل", volumes: ["forest_night": 0.55, "night_crickets": 0.45], isFree: false),
        Preset(name: "عاصفة رعدية دافئة", volumes: ["thunderstorm": 0.65, "fireplace": 0.35], isFree: false),
        Preset(name: "رحلة الطائرة الليلية", volumes: ["airplane_cabin": 0.65, "brown_noise": 0.35], isFree: false),
        Preset(name: "غسالة يدوية وتكييف", volumes: ["manual_washer": 0.55, "ac_hum": 0.45], isFree: false)
    ]

    static func tracks(in category: SleepSoundCategory) -> [SleepSoundTrack] {
        guard category != .all else { return library }
        return library.filter { $0.category == category }
    }
}

@Observable
@MainActor
final class SleepSoundMixerEngine {
    static let freeMaxLayers = 2
    static let previewDurationSeconds: Double = 5.0
    private static let previewTicks = 50 // 50 * 100ms = 5.0s
    private static let previewBaseVolume: Float = 0.78

    var activeVolumes: [String: Float] = [:]
    var sleepTimerMinutesRemaining: Int?
    var lastError: String?

    // 5-second auto-stop preview state
    var previewingTrackID: String?
    var previewSecondsRemaining: Int = 0
    var previewProgress: Double = 0.0
    var lastPreviewedLockedTrack: SleepSoundTrack?

    @ObservationIgnored private var players: [String: AVAudioPlayer] = [:]
    @ObservationIgnored private var sleepTimerTask: Task<Void, Never>?
    @ObservationIgnored private var previewPlayer: AVAudioPlayer?
    @ObservationIgnored private var previewTask: Task<Void, Never>?

    var isPlayingAny: Bool {
        !activeVolumes.isEmpty
    }

    var previewingTrack: SleepSoundTrack? {
        guard let id = previewingTrackID else { return nil }
        return SleepSoundTrack.library.first(where: { $0.id == id })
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

    func isPreviewing(_ trackID: String) -> Bool {
        previewingTrackID == trackID
    }

    func volume(for trackID: String) -> Float {
        activeVolumes[trackID] ?? 0.6
    }

    func startPreview(for track: SleepSoundTrack, isPro: Bool) {
        if previewingTrackID == track.id {
            stopPreview()
            return
        }

        stopPreview()
        lastError = nil
        configureAudioSession()

        guard let url = resolveAudioURL(fileName: track.fileName) else {
            lastError = "تعذر العثور على ملف الصوت \(track.title)."
            return
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = Self.previewBaseVolume
            player.prepareToPlay()
            player.play()

            // Duck currently active mixer tracks so the previewed sound stands out clearly.
            for (id, activePlayer) in players {
                let stored = activeVolumes[id] ?? 0.6
                activePlayer.volume = stored * 0.2
            }

            previewPlayer = player
            previewingTrackID = track.id
            previewSecondsRemaining = Int(Self.previewDurationSeconds)
            previewProgress = 0.0

            if !track.isFree && !isPro {
                lastPreviewedLockedTrack = track
            } else if isPro {
                lastPreviewedLockedTrack = nil
            }

            previewTask = Task { [weak self] in
                for tick in 1...Self.previewTicks {
                    try? await Task.sleep(for: .milliseconds(100))
                    guard let self, !Task.isCancelled else { return }

                    let elapsed = Double(tick) * 0.1
                    self.previewProgress = Double(tick) / Double(Self.previewTicks)
                    self.previewSecondsRemaining = max(1, Int(ceil(Self.previewDurationSeconds - elapsed)))

                    // Smooth fade-out during the last 400ms to prevent an audio click.
                    if tick >= Self.previewTicks - 4 {
                        let remainingSteps = Float(Self.previewTicks - tick)
                        let factor = max(0.0, remainingSteps / 4.0)
                        self.previewPlayer?.volume = Self.previewBaseVolume * factor
                    }
                }
                guard let self, !Task.isCancelled else { return }
                self.stopPreview()
            }
        } catch {
            lastError = "تعذر معاينة \(track.title): \(error.localizedDescription)"
        }
    }

    func stopPreview() {
        previewTask?.cancel()
        previewTask = nil
        previewPlayer?.stop()
        previewPlayer = nil
        previewingTrackID = nil
        previewSecondsRemaining = 0
        previewProgress = 0.0

        // Restore active mixer track volumes.
        for (id, player) in players {
            player.volume = activeVolumes[id] ?? 0.6
        }
    }

    func dismissLockedPreviewBanner() {
        lastPreviewedLockedTrack = nil
    }

    func toggleTrack(_ track: SleepSoundTrack, isPro: Bool) -> Bool {
        stopPreview()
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
        let duckFactor: Float = previewingTrackID != nil ? 0.2 : 1.0
        players[trackID]?.volume = clamped * duckFactor
    }

    func applyMix(_ volumes: [String: Float], isPro: Bool) -> Bool {
        stopPreview()
        let requiredTracks = volumes.keys.compactMap { id in
            SleepSoundTrack.library.first(where: { $0.id == id })
        }
        if !isPro && requiredTracks.contains(where: { !$0.isFree }) {
            return false
        }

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
        stopPreview()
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
