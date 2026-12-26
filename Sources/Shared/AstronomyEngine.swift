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

public struct EclipticConstellation: Identifiable, Sendable, Equatable {
    public var id: Int { index }
    public let index: Int
    public let nameAr: String
    public let nameEn: String
    public let startDegree: Double
    public let seasonAr: String
    public let brightestStarAr: String
    public let astronomyNoteAr: String
}

public struct BirthSkyBodyPosition: Identifiable, Sendable, Equatable {
    public let id: String
    public let nameAr: String
    public let nameEn: String
    public let longitudeDeg: Double
    public let degreeInSector: Int
    public let constellation: EclipticConstellation
    public let colorHex: String
    public let roleNoteAr: String
}

public struct BirthSkyChartSnapshot: Sendable, Equatable {
    public let birthDate: Date
    public let cityName: String
    public let solarConstellation: EclipticConstellation
    public let lunarConstellation: EclipticConstellation
    public let lunarTelemetry: LunarTelemetry
    public let bodies: [BirthSkyBodyPosition]
    public let seasonAr: String
    public let scientificSummaryAr: String
}

public enum AstronomyEngine {
    // Synodic month & reference New Moon (2000-01-06 18:14 UTC)
    private static let synodicMonth = 29.53058867
    private static let referenceNewMoonJD = 2451550.1
    private static let j2000JD = 2451545.0

    public static func julianDay(for date: Date) -> Double {
        return date.timeIntervalSince1970 / 86_400.0 + 2440587.5
    }

    private static func normalizeDegrees(_ deg: Double) -> Double {
        let m = deg.truncatingRemainder(dividingBy: 360.0)
        return m >= 0 ? m : m + 360.0
    }

    public static let eclipticConstellations: [EclipticConstellation] = [
        EclipticConstellation(
            index: 0, nameAr: "الحمل", nameEn: "Aries", startDegree: 0,
            seasonAr: "الربيع", brightestStarAr: "نجم الناطح (Hamal)",
            astronomyNoteAr: "تقع في النصف الشمالي للسماء وتُعد نقطة البداية التاريخية لمسار الشمس الربيعي."
        ),
        EclipticConstellation(
            index: 1, nameAr: "الثور", nameEn: "Taurus", startDegree: 30,
            seasonAr: "الربيع", brightestStarAr: "نجم الدبران (Aldebaran)",
            astronomyNoteAr: "تضم عنقود الثريا الشهير وسديم السرطان، وهي من أبرز كوكبات سماء الشتاء للرصد."
        ),
        EclipticConstellation(
            index: 2, nameAr: "الجوزاء", nameEn: "Gemini", startDegree: 60,
            seasonAr: "الربيع", brightestStarAr: "رأس التوأم المؤخر (Pollux)",
            astronomyNoteAr: "تشتهر بنجميها التوأمين اللامعين وتُعد مركز انطلاق زخة شهب التوأميات السنوية."
        ),
        EclipticConstellation(
            index: 3, nameAr: "السرطان", nameEn: "Cancer", startDegree: 90,
            seasonAr: "الصيف", brightestStarAr: "نجم الطرف (Tarf)",
            astronomyNoteAr: "تحتضن عنقود خلية النحل النجمي (M44) الذي يُرى بمنظار بسيط في الليالي الصافية."
        ),
        EclipticConstellation(
            index: 4, nameAr: "الأسد", nameEn: "Leo", startDegree: 120,
            seasonAr: "الصيف", brightestStarAr: "قلب الأسد (Regulus)",
            astronomyNoteAr: "تشكّل قوساً مميزاً يُعرف بالمنجل، وتضم مجرات حلزونية مشهورة تُعرف بثلاثية الأسد."
        ),
        EclipticConstellation(
            index: 5, nameAr: "العذراء", nameEn: "Virgo", startDegree: 150,
            seasonAr: "الصيف", brightestStarAr: "السماك الأعزل (Spica)",
            astronomyNoteAr: "ثاني أكبر كوكبة في السماء وتحتوي على عنقود العذراء المجري الضخم."
        ),
        EclipticConstellation(
            index: 6, nameAr: "الميزان", nameEn: "Libra", startDegree: 180,
            seasonAr: "الخريف", brightestStarAr: "الزبن الشمالي (Zubeneschamali)",
            astronomyNoteAr: "تقع عند الاعتدال الخريفي تاريخياً حيث يتساوى الليل والنهار في نصف الكرة الشمالي."
        ),
        EclipticConstellation(
            index: 7, nameAr: "العقرب", nameEn: "Scorpius", startDegree: 210,
            seasonAr: "الخريف", brightestStarAr: "قلب العقرب (Antares)",
            astronomyNoteAr: "تقع باتجاه مركز مجرة درب التبانة وتضم النجم العملاق الأحمر قلب العقرب."
        ),
        EclipticConstellation(
            index: 8, nameAr: "القوس", nameEn: "Sagittarius", startDegree: 240,
            seasonAr: "الخريف", brightestStarAr: "قوس الجنوب (Kaus Australis)",
            astronomyNoteAr: "يقع في اتجاهها مركز مجرة درب التبانة وتحتوي على أغنى السدم والعناقيد النجمية."
        ),
        EclipticConstellation(
            index: 9, nameAr: "الجدي", nameEn: "Capricornus", startDegree: 270,
            seasonAr: "الشتاء", brightestStarAr: "ذنب الجدي (Deneb Algedi)",
            astronomyNoteAr: "تمثل بداية الانقلاب الشتوي الفلكي حين تصل الشمس لأقصى ميلان جنوبي."
        ),
        EclipticConstellation(
            index: 10, nameAr: "الدلو", nameEn: "Aquarius", startDegree: 300,
            seasonAr: "الشتاء", brightestStarAr: "سعد السعود (Sadalsuud)",
            astronomyNoteAr: "كوكبة استوائية واسعة تضم سديم الحلزون الشهير وعدداً من العناقيد الكروية."
        ),
        EclipticConstellation(
            index: 11, nameAr: "الحوت", nameEn: "Pisces", startDegree: 330,
            seasonAr: "الشتاء", brightestStarAr: "نجم إيتا الحوت (Alpherg)",
            astronomyNoteAr: "تستضيف اليوم نقطة الاعتدال الربيعي الفلكية ومجرة المروحة M74."
        )
    ]

    public static func constellation(forLongitude deg: Double) -> EclipticConstellation {
        let normalized = normalizeDegrees(deg)
        let idx = Int(floor(normalized / 30.0)) % 12
        return eclipticConstellations[idx]
    }

    public static func birthSkyChart(for date: Date, cityName: String) -> BirthSkyChartSnapshot {
        let jd = julianDay(for: date)
        let n = jd - j2000JD

        // Sun ecliptic longitude (degrees, ~0.5° precision across 1900-2100)
        let sunMeanLon = normalizeDegrees(280.460 + 0.9856474 * n)
        let sunMeanAnomalyRad = normalizeDegrees(357.528 + 0.9856003 * n) * .pi / 180.0
        let sunLon = normalizeDegrees(sunMeanLon + 1.915 * sin(sunMeanAnomalyRad) + 0.020 * sin(2.0 * sunMeanAnomalyRad))

        // Moon ecliptic longitude (degrees)
        let moonMeanLon = normalizeDegrees(218.316 + 13.176396 * n)
        let moonAnomalyRad = normalizeDegrees(134.963 + 13.064993 * n) * .pi / 180.0
        let moonLon = normalizeDegrees(moonMeanLon + 6.289 * sin(moonAnomalyRad))

        // Classical visible planets mean ecliptic longitudes relative to J2000
        let mercuryLon = normalizeDegrees(252.251 + (360.0 / 87.969) * n)
        let venusLon = normalizeDegrees(181.979 + (360.0 / 224.701) * n)
        let marsLon = normalizeDegrees(355.433 + (360.0 / 686.980) * n)
        let jupiterLon = normalizeDegrees(34.351 + (360.0 / 4332.589) * n)
        let saturnLon = normalizeDegrees(50.077 + (360.0 / 10759.22) * n)

        let rawBodies: [(String, String, String, Double, String, String)] = [
            ("sun", "الشمس", "Sun", sunLon, "#F4C95D", "الموقع الظاهري للشمس على دائرة البروج الفلكية في تاريخ ميلادك."),
            ("moon", "القمر", "Moon", moonLon, "#E6F4F7", "الموقع المداري للقمر حول الأرض ومستوى إضاءته ليلة ميلادك."),
            ("mercury", "عطارد", "Mercury", mercuryLon, "#B8C4C9", "أسرع الكواكب دوراناً حول الشمس في قطاعه المداري."),
            ("venus", "الزهرة", "Venus", venusLon, "#F0D28E", "ألمع كواكب المجموعة الشمسية كما يُرصد من الأرض."),
            ("mars", "المريخ", "Mars", marsLon, "#E07A5F", "الكوكب الأحمر في مداره الخارجي المجاور للأرض."),
            ("jupiter", "المشتري", "Jupiter", jupiterLon, "#D9A760", "العملاق الغازي الذي يُكمل دورته المدارية كل 11.86 سنة أرضية."),
            ("saturn", "زحل", "Saturn", saturnLon, "#C9B98A", "صاحب الحلقات الجليدية بدورة مدارية تستغرق 29.45 سنة.")
        ]

        let bodies: [BirthSkyBodyPosition] = rawBodies.map { id, nameAr, nameEn, lon, hex, note in
            let sector = constellation(forLongitude: lon)
            let degInSector = Int(lon.truncatingRemainder(dividingBy: 30.0))
            return BirthSkyBodyPosition(
                id: id,
                nameAr: nameAr,
                nameEn: nameEn,
                longitudeDeg: lon,
                degreeInSector: degInSector,
                constellation: sector,
                colorHex: hex,
                roleNoteAr: note
            )
        }

        let solar = constellation(forLongitude: sunLon)
        let lunar = constellation(forLongitude: moonLon)
        let moonInfo = lunarTelemetry(for: date)

        let summary = "في تاريخ ميلادك كانت الشمس في قطاع كوكبة \(solar.nameAr) الفلكية (\(Int(sunLon.truncatingRemainder(dividingBy: 30.0)))°)، وكان القمر في طور «\(moonInfo.phaseNameAr)» بنسبة إضاءة \(moonInfo.illuminationPercent)% ضمن قطاع كوكبة \(lunar.nameAr)."

        return BirthSkyChartSnapshot(
            birthDate: date,
            cityName: cityName,
            solarConstellation: solar,
            lunarConstellation: lunar,
            lunarTelemetry: moonInfo,
            bodies: bodies,
            seasonAr: solar.seasonAr,
            scientificSummaryAr: summary
        )
    }

    public static func lunarTelemetry(for date: Date = Date()) -> LunarTelemetry {
        let jd = julianDay(for: date)
        let cycles = (jd - referenceNewMoonJD) / synodicMonth
        let frac = cycles - floor(cycles)
        let ageDays = frac * synodicMonth
        let illumination = 0.5 * (1.0 - cos(2.0 * .pi * frac))
        let illPercent = Int((illumination * 100.0).rounded())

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
