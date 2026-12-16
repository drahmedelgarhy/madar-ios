import Foundation

@Observable
@MainActor
final class UserProfileStore {
    private static let onboardedKey = "madar.user.onboarded.v1"
    private static let monthKey = "madar.user.birth_month.v1"
    private static let dayKey = "madar.user.birth_day.v1"
    private static let signKey = "madar.user.sign_slug.v1"
    private static let goalsKey = "madar.user.goals.v1"
    private static let nameKey = "madar.user.display_name.v1"

    static let availableGoals: [String] = [
        "رفع التركيز العميق",
        "تنظيم المزاج والطاقة",
        "بناء عادات ثابتة",
        "التدوين ودلالات الأحلام",
        "فهم نمط شخصيتي والتوافق"
    ]

    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Self.onboardedKey) }
    }

    var birthMonth: Int {
        didSet {
            UserDefaults.standard.set(birthMonth, forKey: Self.monthKey)
            selectedSignSlug = Self.resolveSignSlug(month: birthMonth, day: birthDay)
        }
    }

    var birthDay: Int {
        didSet {
            UserDefaults.standard.set(birthDay, forKey: Self.dayKey)
            selectedSignSlug = Self.resolveSignSlug(month: birthMonth, day: birthDay)
        }
    }

    var selectedSignSlug: String {
        didSet { UserDefaults.standard.set(selectedSignSlug, forKey: Self.signKey) }
    }

    var focusGoals: [String] {
        didSet { UserDefaults.standard.set(focusGoals, forKey: Self.goalsKey) }
    }

    var displayName: String {
        didSet { UserDefaults.standard.set(displayName, forKey: Self.nameKey) }
    }

    var mmddKey: String {
        String(format: "%02d-%02d", birthMonth, birthDay)
    }

    init() {
        let d = UserDefaults.standard
        let savedMonth = d.integer(forKey: Self.monthKey)
        let savedDay = d.integer(forKey: Self.dayKey)
        let month = (1...12).contains(savedMonth) ? savedMonth : 1
        let day = (1...31).contains(savedDay) ? savedDay : 1

        self.hasCompletedOnboarding = d.bool(forKey: Self.onboardedKey)
        self.birthMonth = month
        self.birthDay = day
        self.selectedSignSlug = d.string(forKey: Self.signKey) ?? Self.resolveSignSlug(month: month, day: day)
        self.focusGoals = d.stringArray(forKey: Self.goalsKey) ?? ["رفع التركيز العميق", "تنظيم المزاج والطاقة"]
        self.displayName = d.string(forKey: Self.nameKey) ?? ""
    }

    static func daysCount(forMonth month: Int) -> Int {
        switch month {
        case 2: return 29
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    static let arabicMonths: [String] = [
        "يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
        "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"
    ]

    static func resolveSignSlug(month: Int, day: Int) -> String {
        switch (month, day) {
        case (3, 21...31), (4, 1...19): return "aries"
        case (4, 20...30), (5, 1...20): return "taurus"
        case (5, 21...31), (6, 1...20): return "gemini"
        case (6, 21...30), (7, 1...22): return "cancer"
        case (7, 23...31), (8, 1...22): return "leo"
        case (8, 23...31), (9, 1...22): return "virgo"
        case (9, 23...30), (10, 1...22): return "libra"
        case (10, 23...31), (11, 1...21): return "scorpio"
        case (11, 22...30), (12, 1...21): return "sagittarius"
        case (12, 22...31), (1, 1...19): return "capricorn"
        case (1, 20...31), (2, 1...18): return "aquarius"
        default: return "pisces"
        }
    }
}
