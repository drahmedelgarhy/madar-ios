import Foundation

public struct MadarWidgetSnapshot: Codable, Equatable, Sendable {
    public var todayMoodLabel: String
    public var todayMoodScore: Int
    public var energyPercent: Int
    public var completedPriorities: Int
    public var totalPriorities: Int
    public var topPriorityTitle: String
    public var dailyReflection: String
    public var streakDays: Int
    public var moonPhaseName: String
    public var moonIlluminationPercent: Int
    public var nextEventTitle: String
    public var nextEventDateLabel: String
    public var activeSleepMixLabel: String
    public var updatedAt: Date

    public init(
        todayMoodLabel: String = "هادئ ومُركّز",
        todayMoodScore: Int = 4,
        energyPercent: Int = 78,
        completedPriorities: Int = 1,
        totalPriorities: Int = 3,
        topPriorityTitle: String = "إنجاز المهمة الأهم خلال الصباح",
        dailyReflection: String = "خطوة صغيرة ثابتة كل يوم تصنع فارقاً هادئاً في نهاية الأسبوع.",
        streakDays: Int = 1,
        moonPhaseName: String = "أحدب متزايد",
        moonIlluminationPercent: Int = 78,
        nextEventTitle: String = "البدر المكتمل لشهر ديسمبر",
        nextEventDateLabel: String = "24 ديسمبر 2026",
        activeSleepMixLabel: String = "جاهز للتشغيل",
        updatedAt: Date = Date()
    ) {
        self.todayMoodLabel = todayMoodLabel
        self.todayMoodScore = todayMoodScore
        self.energyPercent = energyPercent
        self.completedPriorities = completedPriorities
        self.totalPriorities = totalPriorities
        self.topPriorityTitle = topPriorityTitle
        self.dailyReflection = dailyReflection
        self.streakDays = streakDays
        self.moonPhaseName = moonPhaseName
        self.moonIlluminationPercent = moonIlluminationPercent
        self.nextEventTitle = nextEventTitle
        self.nextEventDateLabel = nextEventDateLabel
        self.activeSleepMixLabel = activeSleepMixLabel
        self.updatedAt = updatedAt
    }

    public static let placeholder = MadarWidgetSnapshot()
}

public enum AppGroupStore {
    public static let suiteName = "group.com.madarlife.app"
    private static let snapshotKey = "madar.widget.snapshot.v2"

    private static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    public static func saveSnapshot(_ snapshot: MadarWidgetSnapshot) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(snapshot) {
            sharedDefaults.set(data, forKey: snapshotKey)
        }
    }

    public static func loadSnapshot() -> MadarWidgetSnapshot {
        guard let data = sharedDefaults.data(forKey: snapshotKey),
              let decoded = try? JSONDecoder().decode(MadarWidgetSnapshot.self, from: data) else {
            let moon = AstronomyEngine.lunarTelemetry()
            let nextEv = AstronomyEngine.nextEvent()
            return MadarWidgetSnapshot(
                moonPhaseName: moon.phaseNameAr,
                moonIlluminationPercent: moon.illuminationPercent,
                nextEventTitle: nextEv.titleAr,
                nextEventDateLabel: nextEv.displayDateAr
            )
        }
        return decoded
    }
}
