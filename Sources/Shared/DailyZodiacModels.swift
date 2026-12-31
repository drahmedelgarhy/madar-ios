import Foundation

public enum MadarZodiacSign: String, CaseIterable, Identifiable, Codable, Sendable {
    case aries
    case taurus
    case gemini
    case cancer
    case leo
    case virgo
    case libra
    case scorpio
    case sagittarius
    case capricorn
    case aquarius
    case pisces

    public var id: String { rawValue }

    public var nameAr: String {
        switch self {
        case .aries: return "الحمل"
        case .taurus: return "الثور"
        case .gemini: return "الجوزاء"
        case .cancer: return "السرطان"
        case .leo: return "الأسد"
        case .virgo: return "العذراء"
        case .libra: return "الميزان"
        case .scorpio: return "العقرب"
        case .sagittarius: return "القوس"
        case .capricorn: return "الجدي"
        case .aquarius: return "الدلو"
        case .pisces: return "الحوت"
        }
    }

    public var fullNameAr: String { "برج \(nameAr)" }

    public var symbol: String {
        switch self {
        case .aries: return "♈"
        case .taurus: return "♉"
        case .gemini: return "♊"
        case .cancer: return "♋"
        case .leo: return "♌"
        case .virgo: return "♍"
        case .libra: return "♎"
        case .scorpio: return "♏"
        case .sagittarius: return "♐"
        case .capricorn: return "♑"
        case .aquarius: return "♒"
        case .pisces: return "♓"
        }
    }

    public var elementAr: String {
        switch self {
        case .aries, .leo, .sagittarius: return "ناري"
        case .taurus, .virgo, .capricorn: return "ترابي"
        case .gemini, .libra, .aquarius: return "هوائي"
        case .cancer, .scorpio, .pisces: return "مائي"
        }
    }

    public var elementIcon: String {
        switch self {
        case .aries, .leo, .sagittarius: return "flame.fill"
        case .taurus, .virgo, .capricorn: return "leaf.fill"
        case .gemini, .libra, .aquarius: return "wind"
        case .cancer, .scorpio, .pisces: return "drop.fill"
        }
    }

    public var dateRangeAr: String {
        switch self {
        case .aries: return "21 مارس – 19 أبريل"
        case .taurus: return "20 أبريل – 20 مايو"
        case .gemini: return "21 مايو – 20 يونيو"
        case .cancer: return "21 يونيو – 22 يوليو"
        case .leo: return "23 يوليو – 22 أغسطس"
        case .virgo: return "23 أغسطس – 22 سبتمبر"
        case .libra: return "23 سبتمبر – 22 أكتوبر"
        case .scorpio: return "23 أكتوبر – 21 نوفمبر"
        case .sagittarius: return "22 نوفمبر – 21 ديسمبر"
        case .capricorn: return "22 ديسمبر – 19 يناير"
        case .aquarius: return "20 يناير – 18 فبراير"
        case .pisces: return "19 فبراير – 20 مارس"
        }
    }

    public static func from(birthDate: Date) -> MadarZodiacSign {
        let cal = Calendar(identifier: .gregorian)
        let m = cal.component(.month, from: birthDate)
        let d = cal.component(.day, from: birthDate)
        switch (m, d) {
        case (3, 21...31), (4, 1...19): return .aries
        case (4, 20...30), (5, 1...20): return .taurus
        case (5, 21...31), (6, 1...20): return .gemini
        case (6, 21...30), (7, 1...22): return .cancer
        case (7, 23...31), (8, 1...22): return .leo
        case (8, 23...31), (9, 1...22): return .virgo
        case (9, 23...30), (10, 1...22): return .libra
        case (10, 23...31), (11, 1...21): return .scorpio
        case (11, 22...30), (12, 1...21): return .sagittarius
        case (12, 22...31), (1, 1...19): return .capricorn
        case (1, 20...31), (2, 1...18): return .aquarius
        default: return .pisces
        }
    }
}

public struct DailyZodiacGuide: Identifiable, Codable, Equatable, Sendable {
    public let signSlug: String
    public let signNameAr: String
    public let fullNameAr: String?
    public let elementAr: String
    public let dateRangeAr: String
    public let headlineAr: String
    public let summaryAr: String
    public let workAdviceAr: String
    public let relationshipAdviceAr: String
    public let friendshipAdviceAr: String?
    public let financeAdviceAr: String
    public let wellnessAdviceAr: String
    public let goldenTipAr: String
    public let energyScore: Int
    public let focusScore: Int
    public let calmScore: Int
    public let loveScore: Int?
    public let financeScore: Int?
    public let healthScore: Int?
    public let friendshipScore: Int?
    public let bestMatchSlug: String
    public let bestMatchNameAr: String?
    public let friendshipMatchNameAr: String?
    public let luckyColor: String
    public let luckyNumber: Int?
    public let goldenHourAr: String?
    public let actionChecklist: [String]

    public var id: String { signSlug }

    public var displayFullName: String {
        if let full = fullNameAr, !full.isEmpty { return full }
        return "برج \(signNameAr)"
    }

    public var resolvedSign: MadarZodiacSign {
        MadarZodiacSign(rawValue: signSlug) ?? .aries
    }

    public var displayBestMatch: String {
        if let bm = bestMatchNameAr, !bm.isEmpty { return bm }
        return (MadarZodiacSign(rawValue: bestMatchSlug) ?? .libra).fullNameAr
    }

    public var displayFriendshipMatch: String {
        if let fm = friendshipMatchNameAr, !fm.isEmpty { return fm }
        let idx = MadarZodiacSign.allCases.firstIndex(of: resolvedSign) ?? 0
        return MadarZodiacSign.allCases[(idx + 4) % 12].fullNameAr
    }

    public var displayFriendshipAdvice: String {
        if let fa = friendshipAdviceAr, !fa.isEmpty { return fa }
        return "التواصل الصادق مع صديق مقرّب اليوم يمنحك دعماً إيجابياً ويفتح مساحة لأفكار مشتركة مميزة."
    }

    public var resolvedLoveScore: Int { loveScore ?? calmScore }
    public var resolvedHealthScore: Int { healthScore ?? energyScore }
    public var resolvedFinanceScore: Int { financeScore ?? max(68, focusScore - 3) }
    public var resolvedFriendshipScore: Int { friendshipScore ?? min(96, calmScore + 4) }
    public var resolvedLuckyNumber: Int { luckyNumber ?? ((energyScore % 9) + 1) }
    public var resolvedGoldenHour: String { goldenHourAr ?? "10:00 صباحاً – 11:30 صباحاً" }
}

public struct DailyZodiacArticleSectionDTO: Codable, Equatable, Sendable {
    public let heading: String
    public let body: String
}

public struct DailyZodiacArticleDTO: Identifiable, Codable, Equatable, Sendable {
    public let slug: String
    public let signSlug: String?
    public let titleAr: String
    public let categoryLabelAr: String
    public let dateIso: String
    public let dateArabic: String
    public let quickAnswerAr: String
    public let sections: [DailyZodiacArticleSectionDTO]
    public let actionChecklist: [String]

    public var id: String { slug }
}

public struct DailyZodiacDayDTO: Codable, Equatable, Sendable {
    public let dateIso: String
    public let dateArabic: String
    public let guides: [DailyZodiacGuide]
    public let articles: [DailyZodiacArticleDTO]
}

public struct MadarDailyFeedEnvelope: Codable, Equatable, Sendable {
    public let version: Int?
    public let source: String?
    public let brandTitleAr: String?
    public let generatedAtUtc: String?
    public let activeDateIso: String
    public let activeDateArabic: String
    public let days: [DailyZodiacDayDTO]
}

public enum DailyZodiacSharedStore {
    public static let feedURLString = "https://abrag.net/feed/madar-daily.json"
    private static let cachedFeedKey = "madar.daily.zodiac.feed.v3"
    private static let selectedSignKey = "madar.daily.zodiac.selected_sign.v2"

    private static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: AppGroupStore.suiteName) ?? .standard
    }

    public static func saveSelectedSign(_ sign: MadarZodiacSign) {
        sharedDefaults.set(sign.rawValue, forKey: selectedSignKey)
    }

    public static func loadSelectedSign() -> MadarZodiacSign {
        if let raw = sharedDefaults.string(forKey: selectedSignKey),
           let sign = MadarZodiacSign(rawValue: raw) {
            return sign
        }
        return .aries
    }

    public static func saveFeedData(_ data: Data) {
        sharedDefaults.set(data, forKey: cachedFeedKey)
    }

    public static func loadCachedEnvelope() -> MadarDailyFeedEnvelope? {
        guard let data = sharedDefaults.data(forKey: cachedFeedKey) else { return nil }
        return try? JSONDecoder().decode(MadarDailyFeedEnvelope.self, from: data)
    }

    public static func todayIsoString(for date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "Africa/Cairo") ?? .current
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    public static func arabicDateLabel(for date: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "ar")
        f.dateStyle = .long
        return f.string(from: date)
    }

    public static func activeDay(from envelope: MadarDailyFeedEnvelope?, for date: Date = Date()) -> DailyZodiacDayDTO? {
        guard let envelope, !envelope.days.isEmpty else { return nil }
        let todayIso = todayIsoString(for: date)
        if let exact = envelope.days.first(where: { $0.dateIso == todayIso }) {
            return exact
        }
        if let active = envelope.days.first(where: { $0.dateIso == envelope.activeDateIso }) {
            return active
        }
        return envelope.days.last
    }

    public static func guide(
        for sign: MadarZodiacSign,
        on date: Date = Date(),
        from envelope: MadarDailyFeedEnvelope? = nil
    ) -> (guide: DailyZodiacGuide, dateArabic: String) {
        let sourceEnvelope = envelope ?? loadCachedEnvelope()
        if let day = activeDay(from: sourceEnvelope, for: date),
           let found = day.guides.first(where: { $0.signSlug == sign.rawValue }) {
            return (found, day.dateArabic)
        }
        return (offlineFallbackGuide(for: sign, date: date), arabicDateLabel(for: date))
    }

    public static func fetchLatestFeed() async -> MadarDailyFeedEnvelope? {
        guard let url = URL(string: feedURLString) else { return loadCachedEnvelope() }
        do {
            var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
            req.setValue("application/json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: req)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return loadCachedEnvelope()
            }
            let decoded = try JSONDecoder().decode(MadarDailyFeedEnvelope.self, from: data)
            saveFeedData(data)
            return decoded
        } catch {
            return loadCachedEnvelope()
        }
    }

    public static func offlineFallbackGuide(for sign: MadarZodiacSign, date: Date = Date()) -> DailyZodiacGuide {
        let dayOfYear = Calendar(identifier: .gregorian).ordinality(of: .day, in: .year, for: date) ?? 1
        let idx = MadarZodiacSign.allCases.firstIndex(of: sign) ?? 0
        let seed = (dayOfYear * 17 + idx * 31)
        let energy = 74 + (seed % 22)
        let focus = 72 + ((seed / 3) % 24)
        let calm = 75 + ((seed / 5) % 20)
        let love = 76 + ((seed / 2) % 20)
        let finance = 73 + ((seed / 4) % 21)
        let health = 77 + ((seed / 7) % 19)
        let friendship = 79 + ((seed / 6) % 18)
        let matchSign = MadarZodiacSign.allCases[(idx + 4 + (dayOfYear % 3)) % 12]
        let friendSign = MadarZodiacSign.allCases[(idx + 2 + (dayOfYear % 5)) % 12]
        let colors = ["الأزرق البترولي", "الذهبي الدافئ", "الأخضر الزمردي", "الأبيض اللؤلؤي", "الكحلي الهادئ"]
        let color = colors[seed % colors.count]

        return DailyZodiacGuide(
            signSlug: sign.rawValue,
            signNameAr: sign.nameAr,
            fullNameAr: sign.fullNameAr,
            elementAr: sign.elementAr,
            dateRangeAr: sign.dateRangeAr,
            headlineAr: "طاقة متوازنة وفرص هادئة لإنجاز أولوياتك بوضوح",
            summaryAr: "يحمل يومك لـ \(sign.fullNameAr) إيقاعاً عملياً مستقراً يساعدك على ترتيب أفكارك والبدء بالخطوات الأكثر تأثيراً بهدوء وثقة.",
            workAdviceAr: "ركّز على مهمة رئيسية واحدة في النصف الأول من اليوم، وتجنب تشتيت طاقتك في تفاصيل جانبية غير عاجلة.",
            relationshipAdviceAr: "الاستماع الهادئ واللطف في التعبير يفتحان مساحة رائعة للتفاهم وتقوية الروابط العاطفية اليوم.",
            friendshipAdviceAr: "مبادرة لطيفة أو تواصل قصير مع صديق مقرّب اليوم يضفي دفئاً وبهجة مميزة على يومك.",
            financeAdviceAr: "راجع التزاماتك الأساسية قبل أي قرار شراء غير مخطط له؛ الخطوات المدروسة تمنحك راحة أكبر.",
            wellnessAdviceAr: "خصص 10 دقائق مساءً للتنفس الهادئ أو الاستماع لأصوات الطبيعة لتجديد صفائك الذهني قبل النوم.",
            goldenTipAr: "خطوة واحدة متقنة اليوم تصنع فارقاً أعمق من عشر خطوات متعجّلة.",
            energyScore: energy,
            focusScore: focus,
            calmScore: calm,
            loveScore: love,
            financeScore: finance,
            healthScore: health,
            friendshipScore: friendship,
            bestMatchSlug: matchSign.rawValue,
            bestMatchNameAr: matchSign.fullNameAr,
            friendshipMatchNameAr: friendSign.fullNameAr,
            luckyColor: color,
            luckyNumber: (seed % 9) + 1,
            goldenHourAr: "10:00 صباحاً – 11:30 صباحاً",
            actionChecklist: [
                "حدد أهم أولوية ليومك قبل منتصف النهار.",
                "خذ استراحة تنفس 4-7-8 لمدة دقيقتين بين المهام.",
                "تواصل مع صديق أو شخص عزيز بكلمة طيبة اليوم."
            ]
        )
    }
}
