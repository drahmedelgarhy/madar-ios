import Foundation
import WidgetKit

@Observable
@MainActor
final class DailyZodiacService {
    var envelope: MadarDailyFeedEnvelope?
    var selectedSign: MadarZodiacSign
    var isRefreshing: Bool = false

    init() {
        self.selectedSign = DailyZodiacSharedStore.loadSelectedSign()
        self.envelope = DailyZodiacSharedStore.loadCachedEnvelope()
        Task { await refresh() }
    }

    var activeDay: DailyZodiacDayDTO? {
        DailyZodiacSharedStore.activeDay(from: envelope)
    }

    var activeDateArabic: String {
        activeDay?.dateArabic ?? DailyZodiacSharedStore.arabicDateLabel()
    }

    var currentGuide: DailyZodiacGuide {
        DailyZodiacSharedStore.guide(for: selectedSign, from: envelope).guide
    }

    var allTodayGuides: [DailyZodiacGuide] {
        if let guides = activeDay?.guides, !guides.isEmpty {
            return guides
        }
        return MadarZodiacSign.allCases.map { DailyZodiacSharedStore.offlineFallbackGuide(for: $0) }
    }

    func selectSign(_ sign: MadarZodiacSign) {
        selectedSign = sign
        DailyZodiacSharedStore.saveSelectedSign(sign)
        WidgetCenter.shared.reloadTimelines(ofKind: "MadarZodiacDailyWidget")
    }

    func syncSignFromBirthDateIfUnset(_ birthDate: Date) {
        let defaults = UserDefaults(suiteName: AppGroupStore.suiteName) ?? .standard
        if defaults.string(forKey: "madar.daily.zodiac.selected_sign.v2") == nil {
            let inferred = MadarZodiacSign.from(birthDate: birthDate)
            selectSign(inferred)
        }
    }

    func refresh() async {
        isRefreshing = true
        defer { isRefreshing = false }
        if let fetched = await DailyZodiacSharedStore.fetchLatestFeed() {
            self.envelope = fetched
            WidgetCenter.shared.reloadTimelines(ofKind: "MadarZodiacDailyWidget")
        }
    }
}
