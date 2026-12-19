import Foundation
import SwiftData

@Model
final class MoodEntry {
    var id: UUID
    var date: Date
    var moodScore: Int // 1...5
    var moodLabel: String
    var energyPercent: Int // 10...100
    var note: String

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        moodScore: Int,
        moodLabel: String,
        energyPercent: Int,
        note: String = ""
    ) {
        self.id = id
        self.date = date
        self.moodScore = moodScore
        self.moodLabel = moodLabel
        self.energyPercent = energyPercent
        self.note = note
    }
}

@Model
final class DailyPriority {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var dayKey: String

    init(
        id: UUID = UUID(),
        title: String,
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        dayKey: String = DailyPriority.dayKeyString(for: Date())
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.dayKey = dayKey
    }

    static func dayKeyString(for date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

@Model
final class HabitItem {
    var id: UUID
    var title: String
    var iconName: String
    var streakCount: Int
    var lastCompletedDayKey: String
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        title: String,
        iconName: String,
        streakCount: Int = 0,
        lastCompletedDayKey: String = "",
        sortOrder: Int = 0
    ) {
        self.id = id
        self.title = title
        self.iconName = iconName
        self.streakCount = streakCount
        self.lastCompletedDayKey = lastCompletedDayKey
        self.sortOrder = sortOrder
    }

    var isCompletedToday: Bool {
        lastCompletedDayKey == DailyPriority.dayKeyString(for: Date())
    }
}

@Model
final class JournalEntry {
    var id: UUID
    var createdAt: Date
    var prompt: String
    var bodyText: String
    var moodTag: String
    var isVoiceDictated: Bool

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        prompt: String,
        bodyText: String,
        moodTag: String = "تأمل هادئ",
        isVoiceDictated: Bool = false
    ) {
        self.id = id
        self.createdAt = createdAt
        self.prompt = prompt
        self.bodyText = bodyText
        self.moodTag = moodTag
        self.isVoiceDictated = isVoiceDictated
    }
}

@Model
final class PersonalityResult {
    var id: UUID
    var typeCode: String
    var summaryTitle: String
    var createdAt: Date

    init(id: UUID = UUID(), typeCode: String, summaryTitle: String, createdAt: Date = Date()) {
        self.id = id
        self.typeCode = typeCode
        self.summaryTitle = summaryTitle
        self.createdAt = createdAt
    }
}

@Model
final class PollVoteRecord {
    var id: UUID
    var dayKey: String
    var question: String
    var selectedOption: String
    var votedAt: Date

    init(
        id: UUID = UUID(),
        dayKey: String = DailyPriority.dayKeyString(for: Date()),
        question: String,
        selectedOption: String,
        votedAt: Date = Date()
    ) {
        self.id = id
        self.dayKey = dayKey
        self.question = question
        self.selectedOption = selectedOption
        self.votedAt = votedAt
    }
}

@Model
final class SavedSoundMix {
    var id: UUID
    var name: String
    var trackVolumesJSON: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, trackVolumesJSON: String, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.trackVolumesJSON = trackVolumesJSON
        self.createdAt = createdAt
    }

    func decodedVolumes() -> [String: Float] {
        guard let data = trackVolumesJSON.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: Float].self, from: data) else {
            return [:]
        }
        return dict
    }
}

@Model
final class SkyObservationEntry {
    var id: UUID
    var createdAt: Date
    var targetName: String
    var skyClarityRating: Int // 1...5
    var notes: String

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        targetName: String,
        skyClarityRating: Int = 4,
        notes: String = ""
    ) {
        self.id = id
        self.createdAt = createdAt
        self.targetName = targetName
        self.skyClarityRating = skyClarityRating
        self.notes = notes
    }
}

enum MoodOption: Int, CaseIterable, Identifiable {
    case calm = 5
    case motivated = 4
    case balanced = 3
    case distracted = 2
    case tired = 1

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .calm: return "صفاء وهدوء"
        case .motivated: return "حماس وتركيز"
        case .balanced: return "متوازن"
        case .distracted: return "مشتّت الذهن"
        case .tired: return "بحاجة لراحة"
        }
    }

    var symbol: String {
        switch self {
        case .calm: return "leaf.fill"
        case .motivated: return "flame.fill"
        case .balanced: return "circle.lefthalf.filled"
        case .distracted: return "waveform.path.ecg"
        case .tired: return "battery.25percent"
        }
    }
}

enum MadarSeedContent {
    static let defaultHabits: [(String, String)] = [
        ("شرب 8 أكواب ماء", "drop.fill"),
        ("قراءة 15 دقيقة", "book.fill"),
        ("مشي 20 دقيقة", "figure.walk"),
        ("ساعة بدون شاشات قبل النوم", "moon.fill"),
        ("تنظيم مكتب العمل", "tray.full.fill")
    ]

    static let affirmations: [String] = [
        "الوضوح يبدأ بخطوة واحدة هادئة وليس بمحاولة إنجاز كل شيء دفعة واحدة.",
        "حماية تركيزك في أول ساعتين من اليوم هو أفضل استثمار في وقتك.",
        "التقدم الثابت ببطء يتفوق دائماً على الحماس المتقطع.",
        "امنح نفسك دقيقة تنفس عميقة قبل الانتقال من مهمة إلى أخرى.",
        "الالتزام بثلاث أولويات حقيقية يصنع يوماً مريحاً ومنجزاً.",
        "الراحة الواعية جزء من الإنتاجية وليست توقفاً عنها.",
        "توثيق أفكارك يحرّر ذهنك من الضجيج ويزيد جودة قراراتك."
    ]

    static let guidedJournalPrompts: [String] = [
        "ما الإنجاز الصغير الذي تفخر به اليوم؟",
        "ما الشيء الذي استنزف طاقتك اليوم وكيف تتعامل معه بذكاء غداً؟",
        "اذكر ثلاثة أشياء تشعر بالامتنان لوجودها في يومك الآن.",
        "إذا كان بإمكانك حذف مهمة واحدة غير ضرورية هذا الأسبوع، فما هي؟",
        "ما الرسالة التي تود أن تذكر بها نفسك في بداية الغد؟"
    ]

    struct DailyPollQuestion {
        let title: String
        let options: [String]
    }

    static let dailyPolls: [DailyPollQuestion] = [
        DailyPollQuestion(
            title: "ما طريقتك المفضلة لاستعادة التركيز عند الشعور بالتشتت؟",
            options: [
                "إغلاق الإشعارات والعمل لـ 25 دقيقة",
                "تمرين تنفس هادئ لمدة دقيقة",
                "المشي السريع وشرب كوب ماء",
                "ترتيب المهام على ورقة حسب الأهمية"
            ]
        ),
        DailyPollQuestion(
            title: "في أي وقت تشعر أن طاقتك الذهنية في أعلى مستوياتها؟",
            options: [
                "الصباح الباكر (قبل الظهر)",
                "فترة الظهيرة",
                "المساء الهادئ",
                "تتغير حسب جودة النوم"
            ]
        ),
        DailyPollQuestion(
            title: "ما العادة اليومية التي أحدثت أكبر فرق إيجابي في مزاجك مؤخراً؟",
            options: [
                "النوم المنتظم وتقليل السهر",
                "تدوين الأفكار في المفكرة",
                "الحركة والرياضة الخفيفة",
                "تقليل تصفح الشاشات صباحاً"
            ]
        )
    ]

    static func todayAffirmation() -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return affirmations[day % affirmations.count]
    }

    static func todayPoll() -> DailyPollQuestion {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return dailyPolls[day % dailyPolls.count]
    }
}
