import Foundation

@Observable
@MainActor
final class UserProfileStore {
    private static let onboardedKey = "madar.user.onboarded.v2"
    private static let goalsKey = "madar.user.goals.v2"
    private static let nameKey = "madar.user.display_name.v2"
    private static let cityKey = "madar.user.city.v2"

    static let availableGoals: [String] = [
        "النوم العميق وأصوات الاسترخاء",
        "رفع التركيز العميق والإنتاجية",
        "تنظيم المزاج والطاقة اليومية",
        "متابعة القمر والظواهر الفلكية",
        "التدوين اليومي الآمن بـ Face ID"
    ]

    static let availableCities: [String] = [
        "القاهرة", "الرياض", "دبي", "الإسكندرية",
        "عمّان", "الكويت", "الدار البيضاء", "بيروت"
    ]

    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: Self.onboardedKey) }
    }

    var focusGoals: [String] {
        didSet { UserDefaults.standard.set(focusGoals, forKey: Self.goalsKey) }
    }

    var displayName: String {
        didSet { UserDefaults.standard.set(displayName, forKey: Self.nameKey) }
    }

    var selectedCityName: String {
        didSet { UserDefaults.standard.set(selectedCityName, forKey: Self.cityKey) }
    }

    init() {
        let d = UserDefaults.standard
        self.hasCompletedOnboarding = d.bool(forKey: Self.onboardedKey)
        self.focusGoals = d.stringArray(forKey: Self.goalsKey) ?? ["النوم العميق وأصوات الاسترخاء", "متابعة القمر والظواهر الفلكية"]
        self.displayName = d.string(forKey: Self.nameKey) ?? ""
        self.selectedCityName = d.string(forKey: Self.cityKey) ?? "القاهرة"
    }
}
