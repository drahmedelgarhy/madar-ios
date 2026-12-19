import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MadarWidgetBundle: WidgetBundle {
    var body: some Widget {
        MadarDailyWidget()
        MadarMoonWidget()
        MadarSpaceEventWidget()
        MadarFocusLiveActivity()
    }
}

struct MadarWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: MadarWidgetSnapshot
    let moon: LunarTelemetry
    let nextEvent: AstronomicalEvent
}

struct MadarTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MadarWidgetEntry {
        MadarWidgetEntry(
            date: Date(),
            snapshot: .placeholder,
            moon: AstronomyEngine.lunarTelemetry(),
            nextEvent: AstronomyEngine.nextEvent()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MadarWidgetEntry) -> Void) {
        let now = Date()
        completion(
            MadarWidgetEntry(
                date: now,
                snapshot: AppGroupStore.loadSnapshot(),
                moon: AstronomyEngine.lunarTelemetry(for: now),
                nextEvent: AstronomyEngine.nextEvent(from: now)
            )
        )
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MadarWidgetEntry>) -> Void) {
        let now = Date()
        let entry = MadarWidgetEntry(
            date: now,
            snapshot: AppGroupStore.loadSnapshot(),
            moon: AstronomyEngine.lunarTelemetry(for: now),
            nextEvent: AstronomyEngine.nextEvent(from: now)
        )
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

private var madarWidgetBackground: some View {
    LinearGradient(
        colors: [
            Color(red: 0.047, green: 0.125, blue: 0.278),
            Color(red: 0.024, green: 0.067, blue: 0.141)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct MadarDailyWidget: Widget {
    let kind: String = "MadarDailyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MadarTimelineProvider()) { entry in
            MadarDailyWidgetView(entry: entry)
                .containerBackground(for: .widget) { madarWidgetBackground }
        }
        .configurationDisplayName("مدار — التركيز والمزاج")
        .description("تابع مستوى طاقتك ومزاجك وأولوياتك اليومية مباشرة من الشاشة الرئيسية أو شاشة القفل.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct MadarMoonWidget: Widget {
    let kind: String = "MadarMoonWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MadarTimelineProvider()) { entry in
            MadarMoonWidgetView(entry: entry)
                .containerBackground(for: .widget) { madarWidgetBackground }
        }
        .configurationDisplayName("مدار — القمر اليوم")
        .description("تابع طور القمر الحالي ونسبة الإضاءة ومواعيد الشروق والغروب.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct MadarSpaceEventWidget: Widget {
    let kind: String = "MadarSpaceEventWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MadarTimelineProvider()) { entry in
            MadarSpaceEventWidgetView(entry: entry)
                .containerBackground(for: .widget) { madarWidgetBackground }
        }
        .configurationDisplayName("مدار — الحدث السماوي القادم")
        .description("اعرف أقرب ظاهرة فلكية قادمة مثل البدر المكتمل وزخات الشهب والاقترانات.")
        .supportedFamilies([.systemMedium, .accessoryRectangular])
    }
}

struct MadarDailyWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MadarWidgetEntry
    private let gold = Color(red: 0.910, green: 0.769, blue: 0.357)

    var body: some View {
        switch family {
        case .systemSmall:
            VStack(alignment: .trailing, spacing: 8) {
                HStack {
                    Text("\(entry.snapshot.energyPercent)%")
                        .font(.system(.title3, design: .rounded).bold())
                        .foregroundStyle(gold)
                    Spacer()
                    Text("مدار")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Text(entry.snapshot.todayMoodLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("أولويات: \(entry.snapshot.completedPriorities)/\(max(entry.snapshot.totalPriorities, 1))")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .systemMedium:
            HStack(spacing: 14) {
                VStack(alignment: .trailing, spacing: 6) {
                    Text("بوصلة اليوم — مدار")
                        .font(.caption.bold())
                        .foregroundStyle(gold)
                    Text(entry.snapshot.topPriorityTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    Text(entry.snapshot.dailyReflection)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.72))
                        .lineLimit(2)
                }
                Spacer(minLength: 4)
                ZStack {
                    Circle().stroke(Color.white.opacity(0.15), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: CGFloat(min(max(entry.snapshot.energyPercent, 0), 100)) / 100.0)
                        .stroke(gold, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(entry.snapshot.energyPercent)%")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
                .frame(width: 58, height: 58)
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .accessoryCircular:
            Gauge(value: Double(entry.snapshot.energyPercent), in: 0...100) {
                Text("طاقة")
            } currentValueLabel: {
                Text("\(entry.snapshot.energyPercent)%").font(.caption2.bold())
            }
            .gaugeStyle(.accessoryCircular)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("مدار • \(entry.snapshot.energyPercent)%").font(.caption.bold())
                Text(entry.snapshot.topPriorityTitle).font(.caption2).lineLimit(1)
                Text(entry.snapshot.todayMoodLabel).font(.caption2).foregroundStyle(.secondary)
            }
        @unknown default:
            EmptyView()
        }
    }
}

struct MadarMoonWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MadarWidgetEntry
    private let gold = Color(red: 0.910, green: 0.769, blue: 0.357)

    var body: some View {
        switch family {
        case .systemSmall:
            VStack(alignment: .trailing, spacing: 8) {
                HStack {
                    Image(systemName: "moon.fill").foregroundStyle(gold)
                    Spacer()
                    Text("\(entry.moon.illuminationPercent)%")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                }
                Spacer()
                Text(entry.moon.phaseNameAr)
                    .font(.subheadline.bold())
                    .foregroundStyle(gold)
                Text("شروق \(entry.moon.moonriseLabel)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .systemMedium:
            HStack(spacing: 14) {
                VStack(alignment: .trailing, spacing: 6) {
                    Text("القمر اليوم — مدار").font(.caption.bold()).foregroundStyle(gold)
                    Text("\(entry.moon.phaseNameAr) (\(entry.moon.illuminationPercent)%)")
                        .font(.headline.bold()).foregroundStyle(.white)
                    Text("شروق \(entry.moon.moonriseLabel) • غروب \(entry.moon.moonsetLabel)")
                        .font(.caption2).foregroundStyle(.white.opacity(0.8))
                    Text("البعد: \(entry.moon.distanceKm) كم")
                        .font(.caption2).foregroundStyle(.white.opacity(0.7))
                }
                Spacer()
                ZStack {
                    Circle().fill(Color.white.opacity(0.12)).frame(width: 56, height: 56)
                    Image(systemName: entry.moon.illuminationPercent > 80 ? "circle.fill" : "moon.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(Color(red: 0.98, green: 0.93, blue: 0.77))
                }
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .accessoryCircular:
            Gauge(value: Double(entry.moon.illuminationPercent), in: 0...100) {
                Image(systemName: "moon.fill")
            } currentValueLabel: {
                Text("\(entry.moon.illuminationPercent)%").font(.caption2.bold())
            }
            .gaugeStyle(.accessoryCircular)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Label("القمر • \(entry.moon.illuminationPercent)%", systemImage: "moon.fill").font(.caption.bold())
                Text(entry.moon.phaseNameAr).font(.caption2)
                Text("شروق \(entry.moon.moonriseLabel)").font(.caption2).foregroundStyle(.secondary)
            }
        @unknown default:
            EmptyView()
        }
    }
}

struct MadarSpaceEventWidgetView: View {
    let entry: MadarWidgetEntry
    private let gold = Color(red: 0.910, green: 0.769, blue: 0.357)

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            HStack {
                Label("الحدث السماوي القادم", systemImage: "calendar.badge.clock")
                    .font(.caption.bold())
                    .foregroundStyle(gold)
                Spacer()
                Text(entry.nextEvent.categoryAr)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
            Text(entry.nextEvent.titleAr)
                .font(.headline.bold())
                .foregroundStyle(.white)
                .lineLimit(1)
            Text(entry.nextEvent.displayDateAr)
                .font(.caption.bold())
                .foregroundStyle(gold)
            Text(entry.nextEvent.descriptionAr)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.76))
                .lineLimit(2)
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct MadarFocusLiveActivity: Widget {
    private let gold = Color(red: 0.910, green: 0.769, blue: 0.357)
    private let navy = Color(red: 0.047, green: 0.125, blue: 0.278)

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            HStack(spacing: 14) {
                VStack(alignment: .trailing, spacing: 4) {
                    Text(context.attributes.sessionTitle).font(.headline).foregroundStyle(.white)
                    Text(context.state.phaseLabel).font(.caption).foregroundStyle(gold)
                }
                Spacer()
                if context.state.endDate > Date() {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .font(.system(.title2, design: .rounded).monospacedDigit().bold())
                        .foregroundStyle(gold)
                } else {
                    Text("مكتمل").font(.subheadline.bold()).foregroundStyle(.green)
                }
            }
            .padding(16)
            .environment(\.layoutDirection, .rightToLeft)
            .activityBackgroundTint(navy)
            .activitySystemActionForegroundColor(gold)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("تركيز", systemImage: "timer").font(.caption.bold()).foregroundStyle(gold)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.state.endDate > Date() {
                        Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                            .font(.headline.monospacedDigit()).foregroundStyle(.white)
                    } else {
                        Text("تم").font(.caption.bold())
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        Text(context.attributes.sessionTitle).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                        ProgressView(value: min(max(context.state.progress, 0), 1)).tint(gold)
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: "scope").foregroundStyle(gold)
            } compactTrailing: {
                if context.state.endDate > Date() {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .font(.caption2.monospacedDigit().bold()).frame(maxWidth: 44).foregroundStyle(.white)
                } else {
                    Text("✓").foregroundStyle(gold)
                }
            } minimal: {
                Image(systemName: "scope").foregroundStyle(gold)
            }
            .keylineTint(gold)
        }
    }
}
