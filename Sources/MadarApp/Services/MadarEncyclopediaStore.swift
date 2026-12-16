import Foundation

struct BirthdayProfileItem: Codable, Identifiable, Equatable {
    var id: String { mmdd }
    let mmdd: String
    let month: Int
    let day: Int
    let arabicDateLabel: String
    let signSlug: String
    let signNameAr: String
    let archetypeTitleAr: String
    let personalitySummaryAr: String
    let loveStyleAr: String
    let careerStrengthAr: String
    let lifeThemeAr: String
    let luckyStoneAr: String
}

struct CompatibilityPairItem: Codable, Identifiable, Equatable {
    var id: String { pairSlug }
    let pairSlug: String
    let signASlug: String
    let signBSlug: String
    let signANameAr: String
    let signBNameAr: String
    let elementA: String
    let elementB: String
    let overallScore: Int
    let loveScore: Int
    let marriageScore: Int
    let communicationScore: Int
    let workScore: Int
    let friendshipScore: Int
    let harmonyTitleAr: String
    let summaryAr: String
    let loveAnalysisAr: String
    let marriageAnalysisAr: String
    let workAnalysisAr: String
    let strengthsAr: [String]
    let challengesAr: [String]
    let goldenAdviceAr: String
}

struct DreamLibraryItem: Codable, Identifiable, Equatable {
    var id: String { slug }
    let slug: String
    let symbolAr: String
    let letter: String
    let categoryAr: String
    let excerptAr: String
    let psychologyAr: String
    let ibnSirinAr: String
    let nabulsiAr: String
    let forSingleAr: String
    let forMarriedAr: String
    let forPregnantAr: String
    let forManAr: String
    let keywords: [String]
}

struct SignMetaOption: Identifiable, Equatable {
    var id: String { slug }
    let slug: String
    let nameAr: String
}

@Observable
@MainActor
final class MadarEncyclopediaStore {
    static let allSignOptions: [SignMetaOption] = [
        SignMetaOption(slug: "aries", nameAr: "نمط الحمل"),
        SignMetaOption(slug: "taurus", nameAr: "نمط الثور"),
        SignMetaOption(slug: "gemini", nameAr: "نمط الجوزاء"),
        SignMetaOption(slug: "cancer", nameAr: "نمط السرطان"),
        SignMetaOption(slug: "leo", nameAr: "نمط الأسد"),
        SignMetaOption(slug: "virgo", nameAr: "نمط العذراء"),
        SignMetaOption(slug: "libra", nameAr: "نمط الميزان"),
        SignMetaOption(slug: "scorpio", nameAr: "نمط العقرب"),
        SignMetaOption(slug: "sagittarius", nameAr: "نمط القوس"),
        SignMetaOption(slug: "capricorn", nameAr: "نمط الجدي"),
        SignMetaOption(slug: "aquarius", nameAr: "نمط الدلو"),
        SignMetaOption(slug: "pisces", nameAr: "نمط الحوت")
    ]

    var birthdays: [BirthdayProfileItem] = []
    var compatibilityPairs: [CompatibilityPairItem] = []
    var dreams: [DreamLibraryItem] = []

    init() {
        loadBundledData()
    }

    private func loadBundledData() {
        birthdays = decodeBundleJSON("birthdays_366", as: [BirthdayProfileItem].self) ?? []
        compatibilityPairs = decodeBundleJSON("compatibility_144", as: [CompatibilityPairItem].self) ?? []
        dreams = decodeBundleJSON("dreams_library", as: [DreamLibraryItem].self) ?? []
    }

    private func decodeBundleJSON<T: Decodable>(_ filename: String, as type: T.Type) -> T? {
        let url = Bundle.main.url(forResource: filename, withExtension: "json", subdirectory: "Data")
            ?? Bundle.main.url(forResource: filename, withExtension: "json")
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    func birthdayProfile(mmdd: String) -> BirthdayProfileItem? {
        birthdays.first(where: { $0.mmdd == mmdd })
    }

    func todayBirthdayProfile() -> BirthdayProfileItem? {
        let cal = Calendar(identifier: .gregorian)
        let now = Date()
        let m = cal.component(.month, from: now)
        let d = cal.component(.day, from: now)
        return birthdayProfile(mmdd: String(format: "%02d-%02d", m, d))
    }

    func compatibility(signA: String, signB: String) -> CompatibilityPairItem? {
        compatibilityPairs.first(where: { $0.signASlug == signA && $0.signBSlug == signB })
    }

    func availableDreamLetters() -> [String] {
        Array(Set(dreams.map(\.letter))).sorted()
    }

    func searchDreams(query: String, letter: String?) -> [DreamLibraryItem] {
        let cleanQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return dreams.filter { item in
            let matchesLetter = (letter == nil || letter == "الكل" || item.letter == letter)
            guard matchesLetter else { return false }
            guard !cleanQuery.isEmpty else { return true }
            return item.symbolAr.localizedCaseInsensitiveContains(cleanQuery)
                || item.categoryAr.localizedCaseInsensitiveContains(cleanQuery)
                || item.psychologyAr.localizedCaseInsensitiveContains(cleanQuery)
                || item.keywords.contains(where: { $0.localizedCaseInsensitiveContains(cleanQuery) })
        }
    }
}
