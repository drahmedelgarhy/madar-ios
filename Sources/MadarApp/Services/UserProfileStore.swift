import Foundation

@Observable
@MainActor
final class UserProfileStore {
    private static let onboardedKey = "madar.user.onboarded.v2"
    private static let goalsKey = "madar.user.goals.v2"
    private static let nameKey = "madar.user.display_name.v2"
    private static let cityKey = "madar.user.city.v2"
    private static let birthDateKey = "madar.user.birth_date.v2"

    static let availableGoals: [String] = [
        "النوم العميق وأصوات الاسترخاء",
        "رفع التركيز العميق والإنتاجية",
        "تنظيم المزاج والطاقة اليومية",
        "متابعة القمر وخريطة السماء الفلكية",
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

    var birthDate: Date {
        didSet { UserDefaults.standard.set(birthDate.timeIntervalSince1970, forKey: Self.birthDateKey) }
    }

    init() {
        let d = UserDefaults.standard
        self.hasCompletedOnboarding = d.bool(forKey: Self.onboardedKey)
        self.focusGoals = d.stringArray(forKey: Self.goalsKey) ?? ["النوم العميق وأصوات الاسترخاء", "متابعة القمر وخريطة السماء الفلكية"]
        self.displayName = d.string(forKey: Self.nameKey) ?? ""
        self.selectedCityName = d.string(forKey: Self.cityKey) ?? "القاهرة"

        let savedBirth = d.double(forKey: Self.birthDateKey)
        if savedBirth > 0 {
            self.birthDate = Date(timeIntervalSince1970: savedBirth)
        } else {
            var comps = DateComponents()
            comps.year = 1995
            comps.month = 5
            comps.day = 15
            comps.hour = 12
            self.birthDate = Calendar(identifier: .gregorian).date(from: comps) ?? Date()
        }
    }
}
