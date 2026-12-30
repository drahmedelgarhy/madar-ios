import AVFoundation
import Foundation

struct SleepSoundCategoryInfo: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let title: String
    let iconName: String

    static let allCategory = SleepSoundCategoryInfo(id: "all", title: "الكل", iconName: "square.grid.2x2.fill")

    static let defaultCategories: [SleepSoundCategoryInfo] = [
        .allCategory,
        SleepSoundCategoryInfo(id: "nature", title: "الطبيعة والأمطار", iconName: "cloud.rain.fill"),
        SleepSoundCategoryInfo(id: "home", title: "المنزل والنوستالجيا", iconName: "house.fill"),
        SleepSoundCategoryInfo(id: "travel", title: "السفر والمحركات", iconName: "airplane"),
        SleepSoundCategoryInfo(id: "baby", title: "تهدئة الأطفال", iconName: "heart.fill"),
        SleepSoundCategoryInfo(id: "meditation", title: "التأمل والضوضاء", iconName: "waveform")
    ]
}

struct SleepSoundTrack: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let fileName: String
    let isFree: Bool
    let categoryId: String
    let remoteURL: String?

    init(
        id: String,
        title: String,
        subtitle: String,
        iconName: String,
        fileName: String,
        isFree: Bool,
        categoryId: String,
        remoteURL: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.fileName = fileName
        self.isFree = isFree
        self.categoryId = categoryId
        self.remoteURL = remoteURL
    }

    struct Preset: Identifiable, Codable, Equatable {
        let name: String
        let volumes: [String: Float]
        let isFree: Bool

        var id: String { name }
    }

    static let library: [SleepSoundTrack] = [
        // الطبيعة والأمطار (19)
        SleepSoundTrack(id: "rain", title: "مطر هادئ", subtitle: "تسجيل مطر طبيعي متواصل", iconName: "cloud.rain.fill", fileName: "rain", isFree: true, categoryId: "nature"),
        SleepSoundTrack(id: "rain_on_window", title: "مطر على النافذة", subtitle: "قطرات ناعمة على زجاج الغرفة ليلاً", iconName: "window.vertical.closed", fileName: "rain_on_window", isFree: true, categoryId: "nature"),
        SleepSoundTrack(id: "rain_on_tent", title: "مطر على خيمة", subtitle: "إيقاع مطر دافئ فوق سقف الخيمة", iconName: "tent.fill", fileName: "rain_on_tent", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "rain_on_tin_roof", title: "مطر على سقف صفيح", subtitle: "نوستالجيا المطر الهادئ على السقف المعدني", iconName: "cloud.heavyrain.fill", fileName: "rain_on_tin_roof", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "rain_on_leaves", title: "مطر على ورق الشجر", subtitle: "قطرات ناعمة بين أوراق الغابة الخضراء", iconName: "leaf.arrow.triangle.circlepath", fileName: "rain_on_leaves", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "night_rain_street", title: "مطر في شارع هادئ", subtitle: "همس مطر منتصف الليل من نافذة الغرفة", iconName: "cloud.moon.rain.fill", fileName: "night_rain_street", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "distant_rolling_thunder", title: "رعد بعيد وعميق", subtitle: "هدير رعد بعيد دافئ بدون صواعق مفاجئة", iconName: "cloud.bolt.fill", fileName: "distant_rolling_thunder", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "thunderstorm", title: "رعد ومطر غزير", subtitle: "مطر متواصل مع رعد بعيد مريح", iconName: "cloud.bolt.rain.fill", fileName: "thunderstorm", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "ocean", title: "أمواج البحر", subtitle: "مدّ وجزر حقيقي دافئ للشاطئ ليلاً", iconName: "water.waves", fileName: "ocean", isFree: true, categoryId: "nature"),
        SleepSoundTrack(id: "ocean_from_cabin", title: "البحر من داخل شاليه", subtitle: "أمواج مكتومة دافئة خلف جدار خشبي", iconName: "house.lodge.fill", fileName: "ocean_from_cabin", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "stream_water", title: "جدول ماء جارٍ", subtitle: "خرير ماء عذب فوق حصى الغابة", iconName: "drop.fill", fileName: "stream_water", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "waterfall_soft", title: "شلال ماء هادئ", subtitle: "تدفق شلال بعيد لعزل الضجيج بنعومة", iconName: "humidity.fill", fileName: "waterfall_soft", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "courtyard_fountain", title: "نافورة الفناء العربي", subtitle: "خرير نافورة حجرية هادئة في حديقة ليلية", iconName: "drop.circle.fill", fileName: "courtyard_fountain", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "night_crickets", title: "صوت الليل والصراصير", subtitle: "سكون ليل ريفي مع صراصير هادئة", iconName: "moon.stars.fill", fileName: "night_crickets", isFree: true, categoryId: "nature"),
        SleepSoundTrack(id: "forest_night", title: "صوت الغابة ليلاً", subtitle: "نسيم هادئ بين أشجار الصنوبر ليلاً", iconName: "leaf.fill", fileName: "forest_night", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "lake_night_frogs", title: "بحيرة الريف والضفادع", subtitle: "ليلة ريفية دافئة بجانب بحيرة هادئة", iconName: "moon.haze.fill", fileName: "lake_night_frogs", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "dawn_birds_breeze", title: "نسيم الفجر والعصافير", subtitle: "هواء الصباح مع زقزقة عصافير بعيدة", iconName: "sunrise.fill", fileName: "dawn_birds_breeze", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "desert_night_wind", title: "نسيم الصحراء الليلي", subtitle: "هواء ليل ناعم فوق الرمال الهادئة", iconName: "wind", fileName: "desert_night_wind", isFree: false, categoryId: "nature"),
        SleepSoundTrack(id: "snow_wind", title: "نسيم الشتاء الدافئ", subtitle: "رياح شتوية هادئة خلف نافذة الغرفة", iconName: "cloud.snow.fill", fileName: "snow_wind", isFree: false, categoryId: "nature"),

        // المنزل والنوستالجيا (19)
        SleepSoundTrack(id: "egyptian_gas_burner", title: "شعلة النار (طاسة الطعمية)", subtitle: "هدير شعلة الغاز المصرية الدافئ والعميق", iconName: "flame.fill", fileName: "egyptian_gas_burner", isFree: true, categoryId: "home"),
        SleepSoundTrack(id: "kerosene_stove", title: "بابور الجاز", subtitle: "دفء الشعلة المضغوطة المستمر الحقيقي", iconName: "flame.circle.fill", fileName: "kerosene_stove", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "auto_washer", title: "الغسالة الأوتوماتيك", subtitle: "تدحرج حقيقي هادئ ومستمر للغسيل العميق", iconName: "arrow.triangle.2.circlepath.circle.fill", fileName: "auto_washer", isFree: true, categoryId: "home"),
        SleepSoundTrack(id: "manual_washer", title: "الغسالة العادية القديمة", subtitle: "تقليب مروحة سفلية وهدير موتور دافئ", iconName: "washer.fill", fileName: "manual_washer", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "twin_tub_wash", title: "الغسالة الحوضين (غسيل)", subtitle: "دوران متناوب مع رش ماء هادئ ومريح", iconName: "dial.medium.fill", fileName: "twin_tub_wash", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "twin_tub_spin", title: "الغسالة الحوضين (عصّارة)", subtitle: "هدير ثابت ومنخفض لعزل الضجيج ليلاً", iconName: "tornado.circle.fill", fileName: "twin_tub_spin", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "dishwasher_night", title: "غسالة الأطباق الليلية", subtitle: "دورة غسيل هادئة ومكتومة خلف الباب", iconName: "dishwasher.fill", fileName: "dishwasher_night", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "fan", title: "صوت المروحة", subtitle: "همهمة ناعمة وثابتة لمروحة الغرفة", iconName: "fan.fill", fileName: "fan", isFree: true, categoryId: "home"),
        SleepSoundTrack(id: "ceiling_fan", title: "مروحة السقف", subtitle: "إيقاع هواء هادئ ودافئ في غرفة النوم", iconName: "fanblades.fill", fileName: "ceiling_fan", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "ac_hum", title: "صوت التكييف", subtitle: "نسيم بارد ثابت مع رنين الضاغط الهادئ", iconName: "snowflake", fileName: "ac_hum", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "space_heater", title: "الدفاية الكهربائية", subtitle: "هواء شتوي دافئ وهمهمة ناعمة للنوم", iconName: "heater.vertical.fill", fileName: "space_heater", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "exhaust_hood", title: "شفّاط المطبخ الهادئ", subtitle: "همهمة مستمرة لعزل الضجيج وتهدئة الأعصاب", iconName: "aqi.low", fileName: "exhaust_hood", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "fireplace", title: "نار المدفأة الدافئة", subtitle: "دفء الحطب وفرقعة طبيعية ناعمة", iconName: "fireplace.fill", fileName: "fireplace", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "kettle_simmer", title: "براد الشاي الهادئ", subtitle: "غليان خافت دافئ على نار هادئة شتاءً", iconName: "cup.and.saucer.fill", fileName: "kettle_simmer", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "fridge_hum", title: "همهمة الثلاجة ليلاً", subtitle: "سكون المنزل الليلي مع طنين دافئ خافت", iconName: "refrigerator.fill", fileName: "fridge_hum", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "pc_fan_hum", title: "مروحة المكتب للتركيز", subtitle: "همهمة كمبيوتر ناعمة للمذاكرة والعمل", iconName: "desktopcomputer", fileName: "pc_fan_hum", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "page_turning_study", title: "مذاكرة وتقليب الصفحات", subtitle: "تقليب أوراق وكتابة قلم رصاص هادئة", iconName: "book.pages.fill", fileName: "page_turning_study", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "cat_purring", title: "خرخرة قطة هادئة", subtitle: "صوت دافئ حنون يخفض التوتر قبل النوم", iconName: "pawprint.fill", fileName: "cat_purring", isFree: false, categoryId: "home"),
        SleepSoundTrack(id: "clock_ticking", title: "دقات ساعة خشبية", subtitle: "إيقاع بطيء مريح للتركيز والنوم الهادئ", iconName: "clock.fill", fileName: "clock_ticking", isFree: false, categoryId: "home"),

        // السفر والمحركات (7)
        SleepSoundTrack(id: "train", title: "قطار القضبان القديمة", subtitle: "إيقاع سكة الحديد الحقيقي الدافئ بدون صافرة", iconName: "tram.fill", fileName: "train", isFree: true, categoryId: "travel"),
        SleepSoundTrack(id: "night_bus_highway", title: "أتوبيس سفر ليلي", subtitle: "هدير طريق سريع هادئ للنوم العميق", iconName: "bus.fill", fileName: "night_bus_highway", isFree: false, categoryId: "travel"),
        SleepSoundTrack(id: "airplane_cabin", title: "مقصورة الطائرة", subtitle: "هدير رحلة ليلية مستقرة فوق السحاب", iconName: "airplane", fileName: "airplane_cabin", isFree: false, categoryId: "travel"),
        SleepSoundTrack(id: "ship_engine", title: "محرك السفينة", subtitle: "رنين عميق وسط البحر الهادئ ليلاً", iconName: "ferry.fill", fileName: "ship_engine", isFree: false, categoryId: "travel"),
        SleepSoundTrack(id: "wooden_sailboat_creak", title: "قارب خشبي في البحر", subtitle: "تمايل هادئ فوق الماء مع همس الخشب", iconName: "sailboat.fill", fileName: "wooden_sailboat_creak", isFree: false, categoryId: "travel"),
        SleepSoundTrack(id: "car_rain", title: "سيارة تحت المطر", subtitle: "صوت الطريق الدافئ مع مطر على الزجاج", iconName: "car.fill", fileName: "car_rain", isFree: false, categoryId: "travel"),
        SleepSoundTrack(id: "car_idle", title: "محرك سيارة متوقفة", subtitle: "هدير هادئ ومستقر لتنويم الأطفال", iconName: "car.side.fill", fileName: "car_idle", isFree: false, categoryId: "travel"),

        // تهدئة الرضّع والأطفال (6)
        SleepSoundTrack(id: "baby_shushing", title: "صوت «شـشـشـش» للرضّع", subtitle: "إيقاع تهدئة ناعم ومجرّب لنوم الأطفال", iconName: "speaker.wave.2.fill", fileName: "baby_shushing", isFree: false, categoryId: "baby"),
        SleepSoundTrack(id: "womb_heartbeat", title: "نبض هادئ للأطفال", subtitle: "نبض دافئ ناعم لتهدئة الرضّع والاسترخاء", iconName: "heart.fill", fileName: "womb_heartbeat", isFree: false, categoryId: "baby"),
        SleepSoundTrack(id: "lullaby_music_box", title: "صندوق موسيقى ناعم", subtitle: "نغمة خشبية هادئة بطيئة لنوم عميق", iconName: "music.note.list", fileName: "lullaby_music_box", isFree: false, categoryId: "baby"),
        SleepSoundTrack(id: "hair_dryer", title: "مجفف الشعر الدافئ", subtitle: "تدفق هواء ناعم لعزل الضجيج وتهدئة الأطفال", iconName: "wind.circle.fill", fileName: "hair_dryer", isFree: false, categoryId: "baby"),
        SleepSoundTrack(id: "vacuum_cleaner", title: "المكنسة الكهربائية", subtitle: "همهمة ناعمة من غرفة مجاورة لتنويم عميق", iconName: "aqi.medium", fileName: "vacuum_cleaner", isFree: false, categoryId: "baby"),
        SleepSoundTrack(id: "warm_shower", title: "الدُش الدافئ الهادئ", subtitle: "تدفق ماء الاستحمام المريح خلف الباب", iconName: "shower.fill", fileName: "warm_shower", isFree: false, categoryId: "baby"),

        // التأمل والفضاء والضوضاء (7)
        SleepSoundTrack(id: "chinese_flute", title: "الناي الصيني الهادئ", subtitle: "ألحان ناي البامبو البطئية للتأمل والنوم", iconName: "music.note", fileName: "chinese_flute", isFree: true, categoryId: "meditation"),
        SleepSoundTrack(id: "deep_space_drone", title: "همهمة الفضاء العميق", subtitle: "أجواء كونية دافئة للرصد الليلي والنوم", iconName: "globe.americas.fill", fileName: "deep_space_drone", isFree: false, categoryId: "meditation"),
        SleepSoundTrack(id: "tibetan_singing_bowls", title: "أوعية التبت الصوتية", subtitle: "رنين تأملي عميق لتمارين التنفس 4-7-8", iconName: "bell.and.waves.left.and.right.fill", fileName: "tibetan_singing_bowls", isFree: false, categoryId: "meditation"),
        SleepSoundTrack(id: "bamboo_wind_chimes", title: "أجراس الرياح الخشبية", subtitle: "طرقات بامبو ناعمة مع نسيم المساء", iconName: "leaf.circle.fill", fileName: "bamboo_wind_chimes", isFree: false, categoryId: "meditation"),
        SleepSoundTrack(id: "white_noise", title: "الضوضاء البيضاء", subtitle: "عزل ناعم للضجيج الخارجي", iconName: "waveform", fileName: "white_noise", isFree: false, categoryId: "meditation"),
        SleepSoundTrack(id: "pink_noise", title: "الضوضاء الوردية", subtitle: "ترددات متوازنة للنوم العميق", iconName: "waveform.path", fileName: "pink_noise", isFree: false, categoryId: "meditation"),
        SleepSoundTrack(id: "brown_noise", title: "الضوضاء البنية", subtitle: "عمق صوتي فائق لهدوء الأعصاب", iconName: "speaker.wave.3.fill", fileName: "brown_noise", isFree: false, categoryId: "meditation")
    ]

    static let presets: [Preset] = [
        Preset(name: "شعلة النار ومطر الصفيح", volumes: ["egyptian_gas_burner": 0.58, "rain_on_tin_roof": 0.42], isFree: false),
        Preset(name: "الناي الصيني والمطر", volumes: ["chinese_flute": 0.52, "rain_on_window": 0.45], isFree: true),
        Preset(name: "الغسالة الأوتوماتيك والمطر", volumes: ["auto_washer": 0.60, "rain": 0.40], isFree: true),
        Preset(name: "قطار القضبان والمطر", volumes: ["train": 0.58, "rain_on_window": 0.40], isFree: true),
        Preset(name: "مطر النافذة والبحر", volumes: ["rain_on_window": 0.55, "ocean": 0.45], isFree: true),
        Preset(name: "غسالة حوضين ومروحة سقف", volumes: ["twin_tub_wash": 0.55, "ceiling_fan": 0.45], isFree: false),
        Preset(name: "دفء بابور الجاز والشتاء", volumes: ["kerosene_stove": 0.58, "snow_wind": 0.42], isFree: false),
        Preset(name: "غسالة قديمة وتكييف", volumes: ["manual_washer": 0.55, "ac_hum": 0.45], isFree: false),
        Preset(name: "تهدئة الرضّع (شـشـش + نبض)", volumes: ["baby_shushing": 0.55, "womb_heartbeat": 0.45], isFree: false),
        Preset(name: "الفضاء العميق وأوعية التبت", volumes: ["deep_space_drone": 0.55, "tibetan_singing_bowls": 0.45], isFree: false),
        Preset(name: "أتوبيس ليلي ومطر خفيف", volumes: ["night_bus_highway": 0.60, "rain_on_window": 0.35], isFree: false),
        Preset(name: "خرخرة القطة والمدفأة", volumes: ["cat_purring": 0.58, "fireplace": 0.42], isFree: false)
    ]
}

private struct CloudSoundCatalogEnvelope: Codable {
    let version: Int?
    let updatedAt: String?
    let baseAudioURL: String?
    let categories: [SleepSoundCategoryInfo]?
    let tracks: [SleepSoundTrack]
    let presets: [SleepSoundTrack.Preset]?
}

@Observable
@MainActor
final class SleepSoundMixerEngine {
    static let freeMaxLayers = 2
    static let previewDurationSeconds: Double = 5.0
    private static let previewTicks = 50 // 50 * 100ms = 5.0s
    private static let previewBaseVolume: Float = 0.78
    private static let catalogURLString = "https://drahmedelgarhy.github.io/madar-ios/sounds-catalog.json"
    private static let defaultAudioBaseURL = "https://drahmedelgarhy.github.io/madar-ios/sounds/"
    private static let catalogCacheKey = "madar.sounds.catalog.cache.v1"

    // Live dynamic catalog (embedded defaults + over-the-air updates from sounds-catalog.json)
    var tracks: [SleepSoundTrack] = SleepSoundTrack.library
    var categories: [SleepSoundCategoryInfo] = SleepSoundCategoryInfo.defaultCategories
    var presets: [SleepSoundTrack.Preset] = SleepSoundTrack.presets
    var isRefreshingCatalog: Bool = false
    var downloadingTrackIDs: Set<String> = []
    var remoteAudioBaseURL: String = SleepSoundMixerEngine.defaultAudioBaseURL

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

    init() {
        loadCachedCatalog()
        Task { await refreshCatalog() }
    }

    var isPlayingAny: Bool {
        !activeVolumes.isEmpty
    }

    var previewingTrack: SleepSoundTrack? {
        guard let id = previewingTrackID else { return nil }
        return tracks.first(where: { $0.id == id })
    }

    var activeSummaryLabel: String {
        guard !activeVolumes.isEmpty else { return "جاهز للتشغيل" }
        let titles = tracks
            .filter { activeVolumes[$0.id] != nil }
            .map(\.title)
        return titles.isEmpty ? "جاهز للتشغيل" : titles.joined(separator: " + ")
    }

    func tracks(in categoryId: String) -> [SleepSoundTrack] {
        guard categoryId != "all" else { return tracks }
        return tracks.filter { $0.categoryId == categoryId }
    }

    func isTrackActive(_ trackID: String) -> Bool {
        activeVolumes[trackID] != nil
    }

    func isPreviewing(_ trackID: String) -> Bool {
        previewingTrackID == trackID
    }

    func isDownloading(_ trackID: String) -> Bool {
        downloadingTrackIDs.contains(trackID)
    }

    func volume(for trackID: String) -> Float {
        activeVolumes[trackID] ?? 0.6
    }

    // MARK: - Over-The-Air Cloud Sound Catalog Sync
    func refreshCatalog() async {
        guard let url = URL(string: Self.catalogURLString) else { return }
        isRefreshingCatalog = true
        defer { isRefreshingCatalog = false }

        do {
            var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
            req.setValue("application/json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return
            }
            let envelope = try JSONDecoder().decode(CloudSoundCatalogEnvelope.self, from: data)
            applyEnvelope(envelope)
            UserDefaults.standard.set(data, forKey: Self.catalogCacheKey)
        } catch {
            // Silently fall back to cached or bundled library
        }
    }

    private func loadCachedCatalog() {
        guard let data = UserDefaults.standard.data(forKey: Self.catalogCacheKey),
              let envelope = try? JSONDecoder().decode(CloudSoundCatalogEnvelope.self, from: data) else {
            return
        }
        applyEnvelope(envelope)
    }

    private func applyEnvelope(_ envelope: CloudSoundCatalogEnvelope) {
        if let base = envelope.baseAudioURL, !base.isEmpty {
            remoteAudioBaseURL = base.hasSuffix("/") ? base : base + "/"
        }
        if !envelope.tracks.isEmpty {
            // Preserve all cloud catalog tracks, and append any bundled fallback tracks not listed
            var merged = envelope.tracks
            let remoteIDs = Set(envelope.tracks.map(\.id))
            for fallback in SleepSoundTrack.library where !remoteIDs.contains(fallback.id) {
                merged.append(fallback)
            }
            tracks = merged
        }
        if let cats = envelope.categories, !cats.isEmpty {
            if cats.first?.id == "all" {
                categories = cats
            } else {
                categories = [.allCategory] + cats
            }
        }
        if let remotePresets = envelope.presets, !remotePresets.isEmpty {
            presets = remotePresets
        }
    }

    // MARK: - 5-Second Auto-Stop Preview (Supports Bundled + On-Demand Cloud Sounds)
    func startPreview(for track: SleepSoundTrack, isPro: Bool) {
        if previewingTrackID == track.id {
            stopPreview()
            return
        }

        stopPreview()
        lastError = nil
        configureAudioSession()

        if let localURL = resolveLocalAudioURL(fileName: track.fileName) {
            beginPreviewPlayback(for: track, url: localURL, isPro: isPro)
        } else {
            Task { [weak self] in
                guard let self else { return }
                if let downloadedURL = await self.downloadTrackToCache(track) {
                    self.beginPreviewPlayback(for: track, url: downloadedURL, isPro: isPro)
                }
            }
        }
    }

    private func beginPreviewPlayback(for track: SleepSoundTrack, url: URL, isPro: Bool) {
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = Self.previewBaseVolume
            player.prepareToPlay()
            player.play()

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
            tracks.first(where: { $0.id == id })
        }
        if !isPro && requiredTracks.contains(where: { !$0.isFree }) {
            return false
        }

        stopAll()
        var startedAny = false
        for (trackID, vol) in volumes {
            guard let track = tracks.first(where: { $0.id == trackID }) else { continue }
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

    // MARK: - Playback + Automatic Cloud Download & Permanent Offline Cache
    private func startTrack(_ track: SleepSoundTrack, volume: Float) {
        lastError = nil
        configureAudioSession()

        if let localURL = resolveLocalAudioURL(fileName: track.fileName) {
            playLocalTrack(track, url: localURL, volume: volume)
        } else {
            Task { [weak self] in
                guard let self else { return }
                if let downloadedURL = await self.downloadTrackToCache(track) {
                    self.playLocalTrack(track, url: downloadedURL, volume: volume)
                }
            }
        }
    }

    private func playLocalTrack(_ track: SleepSoundTrack, url: URL, volume: Float) {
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

    private func cloudCacheDirectory() -> URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = base.appendingPathComponent("MadarCloudSounds", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func cachedFileURL(fileName: String) -> URL? {
        let clean = fileName.hasSuffix(".m4a") ? fileName : "\(fileName).m4a"
        return cloudCacheDirectory()?.appendingPathComponent(clean)
    }

    private func resolveLocalAudioURL(fileName: String) -> URL? {
        let stem = fileName.replacingOccurrences(of: ".m4a", with: "")
        // 1. Check permanent downloaded cloud cache first (allows over-the-air audio upgrades!)
        if let cached = cachedFileURL(fileName: stem), FileManager.default.fileExists(atPath: cached.path) {
            return cached
        }
        // 2. Check bundled offline app resources
        for ext in ["m4a", "wav", "mp3"] {
            if let url = Bundle.main.url(forResource: stem, withExtension: ext, subdirectory: "Sounds") {
                return url
            }
            if let url = Bundle.main.url(forResource: stem, withExtension: ext) {
                return url
            }
        }
        return nil
    }

    private func downloadTrackToCache(_ track: SleepSoundTrack) async -> URL? {
        let cleanName = track.fileName.hasSuffix(".m4a") ? track.fileName : "\(track.fileName).m4a"
        let urlString = track.remoteURL ?? "\(remoteAudioBaseURL)\(cleanName)"
        guard let remoteURL = URL(string: urlString),
              let destURL = cachedFileURL(fileName: cleanName) else {
            lastError = "تعذر العثور على رابط الصوت \(track.title)."
            return nil
        }

        downloadingTrackIDs.insert(track.id)
        defer { downloadingTrackIDs.remove(track.id) }

        do {
            let (data, response) = try await URLSession.shared.data(from: remoteURL)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), data.count > 1024 else {
                lastError = "تعذر تنزيل صوت \(track.title) الآن. تحقق من الاتصال بالإنترنت."
                return nil
            }
            try data.write(to: destURL, options: .atomic)
            return destURL
        } catch {
            lastError = "تعذر تنزيل \(track.title): \(error.localizedDescription)"
            return nil
        }
    }
}
