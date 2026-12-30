import AppIntents
import SwiftUI
import WidgetKit

enum ZodiacWidgetSignOption: String, AppEnum {
    case auto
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

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "اختيار البرج"

    static var caseDisplayRepresentations: [ZodiacWidgetSignOption: DisplayRepresentation] = [
        .auto: "برجي المختار في التطبيق",
        .aries: "♈ برج الحمل",
        .taurus: "♉ برج الثور",
        .gemini: "♊ برج الجوزاء",
        .cancer: "♋ برج السرطان",
        .leo: "♌ برج الأسد",
        .virgo: "♍ برج العذراء",
        .libra: "♎ برج الميزان",
        .scorpio: "♏ برج العقرب",
        .sagittarius: "♐ برج القوس",
        .capricorn: "♑ برج الجدي",
        .aquarius: "♒ برج الدلو",
        .pisces: "♓ برج الحوت"
    ]

    var resolvedSign: MadarZodiacSign {
        if self == .auto {
            return DailyZodiacSharedStore.loadSelectedSign()
        }
        return MadarZodiacSign(rawValue: rawValue) ?? DailyZodiacSharedStore.loadSelectedSign()
    }
}

struct SelectZodiacWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "تخصيص برجك اليومي"
    static var description = IntentDescription("اختر أحد الأبراج الـ 12 أو اعرض البرج المحفوظ في تطبيق مدار تلقائياً.")

    @Parameter(title: "البرج", default: .auto)
    var sign: ZodiacWidgetSignOption
}

struct MadarZodiacEntry: TimelineEntry {
    let date: Date
    let sign: MadarZodiacSign
    let guide: DailyZodiacGuide
    let dateArabic: String
}

struct MadarZodiacTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> MadarZodiacEntry {
        let sign = MadarZodiacSign.aries
        let result = DailyZodiacSharedStore.guide(for: sign)
        return MadarZodiacEntry(date: Date(), sign: sign, guide: result.guide, dateArabic: result.dateArabic)
    }

    func snapshot(for configuration: SelectZodiacWidgetIntent, in context: Context) async -> MadarZodiacEntry {
        let sign = configuration.sign.resolvedSign
        let result = DailyZodiacSharedStore.guide(for: sign)
        return MadarZodiacEntry(date: Date(), sign: sign, guide: result.guide, dateArabic: result.dateArabic)
    }

    func timeline(for configuration: SelectZodiacWidgetIntent, in context: Context) async -> Timeline<MadarZodiacEntry> {
        let now = Date()
        let sign = configuration.sign.resolvedSign
        // Automatically fetches latest 6-day rolling daily feed in the background
        let envelope = await DailyZodiacSharedStore.fetchLatestFeed()

        var entries: [MadarZodiacEntry] = []
        let current = DailyZodiacSharedStore.guide(for: sign, on: now, from: envelope)
        entries.append(
            MadarZodiacEntry(date: now, sign: sign, guide: current.guide, dateArabic: current.dateArabic)
        )

        // Pre-schedule tomorrow's automatic midnight rollover from the 6-day rolling window
        let cal = Calendar(identifier: .gregorian)
        if let tomorrowStart = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: now)) {
            let tomorrow = DailyZodiacSharedStore.guide(for: sign, on: tomorrowStart, from: envelope)
            entries.append(
                MadarZodiacEntry(
                    date: tomorrowStart,
                    sign: sign,
                    guide: tomorrow.guide,
                    dateArabic: tomorrow.dateArabic
                )
            )
        }

        let nextRefresh = cal.date(byAdding: .hour, value: 3, to: now) ?? now.addingTimeInterval(10800)
        return Timeline(entries: entries, policy: .after(nextRefresh))
    }
}

private var zodiacWidgetBg: some View {
    LinearGradient(
        colors: [
            Color(red: 0.031, green: 0.184, blue: 0.231),
            Color(red: 0.075, green: 0.388, blue: 0.459)
        ],
        startPoint: .topTrailing,
        endPoint: .bottomLeading
    )
}

private let zodiacMintAccent = Color(red: 0.620, green: 0.898, blue: 0.933)

struct MadarZodiacDailyWidget: Widget {
    let kind: String = "MadarZodiacDailyWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: SelectZodiacWidgetIntent.self,
            provider: MadarZodiacTimelineProvider()
        ) { entry in
            MadarZodiacWidgetView(entry: entry)
                .containerBackground(for: .widget) { zodiacWidgetBg }
        }
        .configurationDisplayName("مدار — برجك اليومي وطاقة اليوم")
        .description("تابع طاقة برجك ونصيحة اليوم ومؤشرات التركيز والهدوء لجميع الأبراج الـ 12 بتحديث يومي تلقائي.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct MadarZodiacWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MadarZodiacEntry

    var body: some View {
        switch family {
        case .systemSmall:
            VStack(alignment: .trailing, spacing: 6) {
                HStack {
                    Text(entry.sign.symbol)
                        .font(.title3)
                        .foregroundStyle(zodiacMintAccent)
                    Spacer()
                    Text("\(entry.guide.energyScore)%")
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundStyle(zodiacMintAccent)
                }

                Text(entry.guide.displayFullName)
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(entry.guide.headlineAr)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.86))
                    .lineLimit(3)

                Spacer(minLength: 0)

                Text("طاقة اليوم • \(entry.sign.elementAr)")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(zodiacMintAccent)
                    .lineLimit(1)
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .systemMedium:
            HStack(spacing: 12) {
                VStack(alignment: .trailing, spacing: 5) {
                    HStack(spacing: 6) {
                        Text("\(entry.sign.symbol) \(entry.guide.displayFullName)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                        Text("• \(entry.sign.elementAr)")
                            .font(.caption2.bold())
                            .foregroundStyle(zodiacMintAccent)
                    }

                    Text(entry.guide.headlineAr)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)

                    Text(entry.guide.goldenTipAr)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.82))
                        .lineLimit(2)

                    HStack(spacing: 10) {
                        Text("تركيز \(entry.guide.focusScore)%")
                        Text("•")
                        Text("هدوء \(entry.guide.calmScore)%")
                        Text("•")
                        Text(entry.guide.displayBestMatch)
                    }
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(zodiacMintAccent)
                    .lineLimit(1)
                }

                Spacer(minLength: 2)

                ZStack {
                    Circle().stroke(Color.white.opacity(0.18), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: CGFloat(min(max(entry.guide.energyScore, 0), 100)) / 100.0)
                        .stroke(zodiacMintAccent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 1) {
                        Text("\(entry.guide.energyScore)%")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundStyle(.white)
                        Text("طاقة")
                            .font(.system(size: 9))
                            .foregroundStyle(zodiacMintAccent)
                    }
                }
                .frame(width: 58, height: 58)
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .accessoryCircular:
            Gauge(value: Double(entry.guide.energyScore), in: 0...100) {
                Text(entry.sign.symbol)
            } currentValueLabel: {
                Text("\(entry.guide.energyScore)%").font(.caption2.bold())
            }
            .gaugeStyle(.accessoryCircular)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("\(entry.sign.symbol) \(entry.guide.displayFullName) • \(entry.guide.energyScore)%")
                    .font(.caption.bold())
                    .lineLimit(1)
                Text(entry.guide.headlineAr)
                    .font(.caption2)
                    .lineLimit(2)
            }

        @unknown default:
            EmptyView()
        }
    }
}
