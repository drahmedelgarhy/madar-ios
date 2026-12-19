import Foundation

public struct LunarTelemetry: Sendable, Equatable {
    public let phaseNameAr: String
    public let illuminationPercent: Int
    public let phaseFraction: Double // 0.0 = New, 0.5 = Full, 1.0 = New
    public let ageDays: Double
    public let distanceKm: Int
    public let moonriseLabel: String
    public let moonsetLabel: String
}

public struct MoonMilestone: Identifiable, Sendable {
    public var id: String { "\(titleAr)-\(dateLabel)" }
    public let titleAr: String
    public let dateLabel: String
    public let phaseFraction: Double
    public let isUpcoming: Bool
}

public struct PlanetInfo: Identifiable, Sendable, Equatable {
    public let id: String
    public let nameAr: String
    public let nameEn: String
    public let typeAr: String
    public let diameterKm: Int
    public let earthMassRatio: Double
    public let avgTempC: Int
    public let moonsCount: Int
    public let distanceAU: Double
    public let colorHex: String
    public let orbitalPeriodDays: Double
    public let visibilityTipAr: String
    public let factAr: String

    public func currentSkyAngleDegrees(for date: Date = Date()) -> Double {
        let days = date.timeIntervalSince1970 / 86_400.0
        let raw = (days / orbitalPeriodDays) * 360.0
        let mod = raw.truncatingRemainder(dividingBy: 360.0)
        return mod >= 0 ? mod : mod + 360.0
    }
}

public struct AstronomicalEvent: Identifiable, Sendable, Equatable {
    public let id: String
    public let titleAr: String
    public let categoryAr: String
    public let dateIso: String
    public let displayDateAr: String
    public let descriptionAr: String
    public let nakedEyeVisible: Bool

    public var eventDate: Date {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "Africa/Cairo") ?? .current
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.date(from: "\(dateIso) 20:00") ?? Date()
    }
}

public enum AstronomyEngine {
    // Synodic month & reference New Moon (2000-01-06 18:14 UTC)
    private static let synodicMonth = 29.53058867
    private static let referenceNewMoonJD = 2451550.1

    public static func julianDay(for date: Date) -> Double {
        return date.timeIntervalSince1970 / 86_400.0 + 2440587.5
    }

    public static func lunarTelemetry(for date: Date = Date()) -> LunarTelemetry {
        let jd = julianDay(for: date)
        let cycles = (jd - referenceNewMoonJD) / synodicMonth
        let frac = cycles - floor(cycles)
        let ageDays = frac * synodicMonth
        let illumination = 0.5 * (1.0 - cos(2.0 * .pi * frac))
        let illPercent = Int((illumination * 100.0).rounded())

        // Approximate perigee/apogee modulation
        let anomalistic = (jd - 2451562.2) / 27.554551
        let distKm = Int((385000.0 - 20905.0 * cos(2.0 * .pi * anomalistic)).rounded())

        let phaseName: String
        switch frac {
        case 0..<0.04, 0.96...1.0:
            phaseName = "محاق"
        case 0.04..<0.21:
            phaseName = "هلال متزايد"
        case 0.21..<0.29:
            phaseName = "تربيع أول"
        case 0.29..<0.46:
            phaseName = "أحدب متزايد"
        case 0.46..<0.54:
            phaseName = "بدر مكتمل"
        case 0.54..<0.71:
            phaseName = "أحدب متناقص"
        case 0.71..<0.79:
            phaseName = "تربيع أخير"
        default:
            phaseName = "هلال متناقص"
        }

        // Approximate moonrise/moonset shift (~50 min later per lunar day)
        let riseHour = Int((6.0 + frac * 24.0).truncatingRemainder(dividingBy: 24.0))
        let setHour = Int((riseHour + 12) % 24)
        let riseMin = Int(((frac * 24.0) - floor(frac * 24.0)) * 60.0)
        let riseLabel = String(format: "%02d:%02d", riseHour, riseMin)
        let setLabel = String(format: "%02d:%02d", setHour, riseMin)

        return LunarTelemetry(
            phaseNameAr: phaseName,
            illuminationPercent: illPercent,
            phaseFraction: frac,
            ageDays: ageDays,
            distanceKm: distKm,
            moonriseLabel: riseLabel,
            moonsetLabel: setLabel
        )
    }

    public static func upcomingMoonMilestones(from date: Date = Date()) -> [MoonMilestone] {
        let targets: [(String, Double)] = [
            ("محاق", 0.0),
            ("تربيع أول", 0.25),
            ("بدر مكتمل", 0.50),
            ("تربيع أخير", 0.75)
        ]
        let current = lunarTelemetry(for: date).phaseFraction
        let df = DateFormatter()
        df.locale = Locale(identifier: "ar")
        df.dateFormat = "d MMMM"

        return targets.map { name, targetFrac in
            var delta = targetFrac - current
            if delta < 0 { delta += 1.0 }
            let daysAhead = delta * synodicMonth
            let targetDate = Calendar.current.date(byAdding: .hour, value: Int(daysAhead * 24.0), to: date) ?? date
            return MoonMilestone(
                titleAr: name,
                dateLabel: df.string(from: targetDate),
                phaseFraction: targetFrac,
                isUpcoming: daysAhead < 8.0
            )
        }
    }

    public static let planets: [PlanetInfo] = [
        PlanetInfo(
            id: "mercury", nameAr: "عطارد", nameEn: "Mercury", typeAr: "صخري",
            diameterKm: 4879, earthMassRatio: 0.055, avgTempC: 167, moonsCount: 0, distanceAU: 0.39,
            colorHex: "#B8B5AD", orbitalPeriodDays: 87.97,
            visibilityTipAr: "يظهر منخفضاً قرب الأفق الشرقي قبيل الشروق أو الغربي بعد الغروب.",
            factAr: "أصغر كواكب المجموعة الشمسية وأسرعها دوراناً حول الشمس."
        ),
        PlanetInfo(
            id: "venus", nameAr: "الزهرة", nameEn: "Venus", typeAr: "صخري",
            diameterKm: 12104, earthMassRatio: 0.815, avgTempC: 464, moonsCount: 0, distanceAU: 0.72,
            colorHex: "#E8C984", orbitalPeriodDays: 224.70,
            visibilityTipAr: "ألمع كواكب السماء بعد القمر؛ يسهل رصده بالعين المجردة.",
            factAr: "يدور حول محوره بعكس اتجاه معظم الكواكب وتغطيه سحب كثيفة."
        ),
        PlanetInfo(
            id: "earth", nameAr: "الأرض", nameEn: "Earth", typeAr: "صخري",
            diameterKm: 12742, earthMassRatio: 1.0, avgTempC: 15, moonsCount: 1, distanceAU: 1.0,
            colorHex: "#4D94E6", orbitalPeriodDays: 365.25,
            visibilityTipAr: "موطننا الأزرق ونقطة المرجع لكل الحسابات الفلكية.",
            factAr: "الكوكب الوحيد المعروف باحتضانه للحياة والماء السائل على سطحه."
        ),
        PlanetInfo(
            id: "mars", nameAr: "المريخ", nameEn: "Mars", typeAr: "صخري",
            diameterKm: 6779, earthMassRatio: 0.107, avgTempC: -65, moonsCount: 2, distanceAU: 1.52,
            colorHex: "#D96A4A", orbitalPeriodDays: 686.98,
            visibilityTipAr: "يتميّز بلونه الأحمر البرتقالي الواضح في السماء الليلية.",
            factAr: "يضم أعلى بركان معروف في المجموعة الشمسية (أوليمبوس مونس)."
        ),
        PlanetInfo(
            id: "jupiter", nameAr: "المشتري", nameEn: "Jupiter", typeAr: "غازي عملاق",
            diameterKm: 139820, earthMassRatio: 317.8, avgTempC: -110, moonsCount: 95, distanceAU: 5.20,
            colorHex: "#E2B576", orbitalPeriodDays: 4332.59,
            visibilityTipAr: "ممتاز للرصد بالعين المجردة؛ وبمنظار بسيط تظهر أقماره الأربعة الكبرى.",
            factAr: "أكبر كواكب المجموعة الشمسية، وحجمه يتسع لأكثر من 1,300 كوكب أرض."
        ),
        PlanetInfo(
            id: "saturn", nameAr: "زحل", nameEn: "Saturn", typeAr: "غازي عملاق",
            diameterKm: 116460, earthMassRatio: 95.2, avgTempC: -140, moonsCount: 146, distanceAU: 9.58,
            colorHex: "#D8C28B", orbitalPeriodDays: 10759.22,
            visibilityTipAr: "يمكن تمييز حلقاته الجليدية المذهلة عبر تلسكوب مبتدئين صغير.",
            factAr: "يشتهر بنظام حلقات جليدية واسعة وكثافته أقل من كثافة الماء."
        ),
        PlanetInfo(
            id: "uranus", nameAr: "أورانوس", nameEn: "Uranus", typeAr: "عملاق جليدي",
            diameterKm: 50724, earthMassRatio: 14.5, avgTempC: -195, moonsCount: 28, distanceAU: 19.2,
            colorHex: "#7ED2DE", orbitalPeriodDays: 30688.5,
            visibilityTipAr: "يتطلب منظاراً أو تلسكوباً في سماء مظلمة بعيدة عن إضاءة المدن.",
            factAr: "يدور مائلاً على جانبه بزاوية 98 درجة تقريباً."
        ),
        PlanetInfo(
            id: "neptune", nameAr: "نبتون", nameEn: "Neptune", typeAr: "عملاق جليدي",
            diameterKm: 49244, earthMassRatio: 17.1, avgTempC: -200, moonsCount: 16, distanceAU: 30.05,
            colorHex: "#4973DE", orbitalPeriodDays: 60195.0,
            visibilityTipAr: "لا يُرى بالعين المجردة لبعده الشديد؛ يُرصد بتلسكوب متوسط.",
            factAr: "تهب على سطحه أسرع الرياح في المجموعة الشمسية."
        )
    ]

    public static let eventsCalendar: [AstronomicalEvent] = [
        AstronomicalEvent(
            id: "full-moon-dec-2026",
            titleAr: "البدر المكتمل لشهر ديسمبر",
            categoryAr: "طور قمر",
            dateIso: "2026-12-24",
            displayDateAr: "24 ديسمبر 2026",
            descriptionAr: "يبلغ القمر نسبة إضاءة 100% ويكون مثالياً للتصوير والرصد بالعين المجردة طوال الليل.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "quadrantids-2027",
            titleAr: "ذروة زخة شهب الرباعيات",
            categoryAr: "زخة شهب",
            dateIso: "2027-01-03",
            displayDateAr: "3 يناير 2027",
            descriptionAr: "واحدة من أنشط زخات الشهب الشتوية وقد تصل إلى 80 شهاباً في الساعة قبل الفجر.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "moon-jupiter-jan-2027",
            titleAr: "اقتران القمر والمشتري",
            categoryAr: "اقتران",
            dateIso: "2027-01-23",
            displayDateAr: "23 يناير 2027",
            descriptionAr: "منظر سماوي رائع حيث يظهر كوكب المشتري اللامع بجوار القمر مباشرة بعد الغروب.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "lunar-eclipse-feb-2027",
            titleAr: "خسوف قمري شبه ظلي",
            categoryAr: "خسوف",
            dateIso: "2027-02-20",
            displayDateAr: "20 فبراير 2027",
            descriptionAr: "يعبر القمر خلال شبه ظل الأرض فينخفض سطوعه تدريجياً بطريقة هادئة وجميلة.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "vernal-equinox-2027",
            titleAr: "الاعتدال الربيعي",
            categoryAr: "فصل فلكي",
            dateIso: "2027-03-20",
            displayDateAr: "20 مارس 2027",
            descriptionAr: "يتساوى طول الليل والنهار تقريباً في نصف الكرة الأرضية الشمالي إيذاناً ببداية الربيع.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "lyrids-2027",
            titleAr: "ذروة زخة شهب القيثاريات",
            categoryAr: "زخة شهب",
            dateIso: "2027-04-22",
            displayDateAr: "22 أبريل 2027",
            descriptionAr: "زخة شهب ربيعية هادئة بمعدل 18 شهاباً في الساعة في السماء المظلمة.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "summer-solstice-2027",
            titleAr: "الانقلاب الصيفي",
            categoryAr: "فصل فلكي",
            dateIso: "2027-06-21",
            displayDateAr: "21 يونيو 2027",
            descriptionAr: "أطول نهار وأقصر ليل في نصف الكرة الشمالي حيث تصل الشمس إلى أقصى ارتفاع لها.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "perseids-2027",
            titleAr: "ذروة زخة شهب البرشاويات",
            categoryAr: "زخة شهب",
            dateIso: "2027-08-12",
            displayDateAr: "12 أغسطس 2027",
            descriptionAr: "أشهر زخة شهب في العام وأكثرها متعة للرصد في ليالي الصيف الصافية.",
            nakedEyeVisible: true
        ),
        AstronomicalEvent(
            id: "geminids-2027",
            titleAr: "ذروة زخة شهب التوأميات",
            categoryAr: "زخة شهب",
            dateIso: "2027-12-14",
            displayDateAr: "14 ديسمبر 2027",
            descriptionAr: "أقوى زخة شهب سنوية بمعدل قد يتجاوز 100 شهاب ملون في الساعة.",
            nakedEyeVisible: true
        )
    ]

    public static func upcomingEvents(from date: Date = Date()) -> [AstronomicalEvent] {
        let startOfToday = Calendar.current.startOfDay(for: date)
        let future = eventsCalendar.filter { $0.eventDate >= startOfToday }
        return future.isEmpty ? eventsCalendar : future
    }

    public static func nextEvent(from date: Date = Date()) -> AstronomicalEvent {
        upcomingEvents(from: date).first ?? eventsCalendar[0]
    }
}
