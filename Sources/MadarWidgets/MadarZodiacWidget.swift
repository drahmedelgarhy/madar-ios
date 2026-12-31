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
        let envelope = await DailyZodiacSharedStore.fetchLatestFeed()

        var entries: [MadarZodiacEntry] = []
        let current = DailyZodiacSharedStore.guide(for: sign, on: now, from: envelope)
        entries.append(
            MadarZodiacEntry(date: now, sign: sign, guide: current.guide, dateArabic: current.dateArabic)
        )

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
            Color(red: 0.031, green: 0.165, blue: 0.220),
            Color(red: 0.067, green: 0.345, blue: 0.425)
        ],
        startPoint: .topTrailing,
        endPoint: .bottomLeading
    )
}

private let zodiacMintAccent = Color(red: 0.620, green: 0.898, blue: 0.933)
private let zodiacGoldAccent = Color(red: 0.957, green: 0.816, blue: 0.478)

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
        .description("ويدجت شامل يتجدد يومياً: المهنة، الحب، الصداقة، الصحة، الطاقة، والنصيحة الذهبية لجميع الأبراج الـ 12.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular])
    }
}

struct MadarZodiacWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MadarZodiacEntry

    var body: some View {
        switch family {
        case .systemSmall:
            VStack(alignment: .trailing, spacing: 5) {
                HStack {
                    Text(entry.sign.symbol)
                        .font(.title3)
                        .foregroundStyle(zodiacGoldAccent)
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
                    .foregroundStyle(.white.opacity(0.88))
                    .lineLimit(2)

                Spacer(minLength: 0)

                HStack(spacing: 6) {
                    Text("مهنة \(entry.guide.focusScore)%")
                    Text("•")
                    Text("حب \(entry.guide.resolvedLoveScore)%")
                }
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(zodiacGoldAccent)
                .lineLimit(1)
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .systemMedium:
            HStack(spacing: 12) {
                VStack(alignment: .trailing, spacing: 5) {
                    HStack(spacing: 5) {
                        Text("\(entry.sign.symbol) \(entry.guide.displayFullName)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                        Text("• \(entry.sign.elementAr)")
                            .font(.caption2.bold())
                            .foregroundStyle(zodiacGoldAccent)
                    }

                    Text(entry.guide.headlineAr)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .lineLimit(2)

                    Text(entry.guide.goldenTipAr)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.84))
                        .lineLimit(2)

                    HStack(spacing: 8) {
                        Text("مهنة \(entry.guide.focusScore)%")
                        Text("حب \(entry.guide.resolvedLoveScore)%")
                        Text("صحة \(entry.guide.resolvedHealthScore)%")
                        Text("صداقة \(entry.guide.resolvedFriendshipScore)%")
                    }
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundStyle(zodiacMintAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 2)

                VStack(spacing: 4) {
                    ZStack {
                        Circle().stroke(Color.white.opacity(0.18), lineWidth: 5.5)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(max(entry.guide.energyScore, 0), 100)) / 100.0)
                            .stroke(zodiacGoldAccent, style: StrokeStyle(lineWidth: 5.5, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        VStack(spacing: 0) {
                            Text("\(entry.guide.energyScore)%")
                                .font(.caption.bold().monospacedDigit())
                                .foregroundStyle(.white)
                            Text("طاقة")
                                .font(.system(size: 8.5))
                                .foregroundStyle(zodiacMintAccent)
                        }
                    }
                    .frame(width: 54, height: 54)

                    Text(entry.guide.displayBestMatch)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(1)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .systemLarge:
            VStack(alignment: .trailing, spacing: 10) {
                // Header
                HStack(alignment: .center, spacing: 10) {
                    ZStack {
                        Circle().fill(Color.white.opacity(0.15)).frame(width: 44, height: 44)
                        Text(entry.sign.symbol).font(.title2).foregroundStyle(zodiacGoldAccent)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(entry.guide.displayFullName) • \(entry.sign.elementAr)")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                        Text("برجك اليومي وطاقة اليوم • \(entry.dateArabic)")
                            .font(.caption2)
                            .foregroundStyle(zodiacMintAccent)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text("\(entry.guide.energyScore)%")
                        .font(.title3.bold().monospacedDigit())
                        .foregroundStyle(zodiacGoldAccent)
                }

                Text(entry.guide.headlineAr)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(2)

                // 4 Comprehensive Metric Pills
                HStack(spacing: 6) {
                    largeMetricPill("المهنة", entry.guide.focusScore)
                    largeMetricPill("الحب", entry.guide.resolvedLoveScore)
                    largeMetricPill("الصداقة", entry.guide.resolvedFriendshipScore)
                    largeMetricPill("الصحة", entry.guide.resolvedHealthScore)
                }

                // Detailed Daily Aspects (Career, Love, Friendship, Health)
                VStack(alignment: .leading, spacing: 6) {
                    largeAspectRow(icon: "briefcase.fill", title: "مهنياً", text: entry.guide.workAdviceAr)
                    largeAspectRow(icon: "heart.fill", title: "عاطفياً", text: entry.guide.relationshipAdviceAr)
                    largeAspectRow(icon: "person.2.fill", title: "الصداقة", text: entry.guide.displayFriendshipAdvice)
                    largeAspectRow(icon: "figure.mind.and.body", title: "صحياً", text: entry.guide.wellnessAdviceAr)
                }

                Spacer(minLength: 0)

                // Bottom Golden Highlights Bar
                HStack(spacing: 8) {
                    Label("حب: \(entry.guide.displayBestMatch)", systemImage: "heart.circle.fill")
                    Spacer()
                    Label("صداقة: \(entry.guide.displayFriendshipMatch)", systemImage: "person.2.circle.fill")
                    Spacer()
                    Text("اللون: \(entry.guide.luckyColor)")
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(zodiacGoldAccent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(0.12)))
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

    private func largeMetricPill(_ title: String, _ score: Int) -> some View {
        VStack(spacing: 2) {
            Text("\(score)%")
                .font(.caption.bold().monospacedDigit())
                .foregroundStyle(.white)
            Text(title)
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundStyle(zodiacMintAccent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(0.12)))
    }

    private func largeAspectRow(icon: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10.5))
                .foregroundStyle(zodiacGoldAccent)
                .frame(width: 14)
                .padding(.top, 2)
            Text("\(title): \(text)")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.90))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
