import ActivityKit
import SwiftUI
import WidgetKit

@main
struct MadarWidgetBundle: WidgetBundle {
    var body: some Widget {
        MadarDailyWidget()
        MadarFocusLiveActivity()
    }
}

struct MadarWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: MadarWidgetSnapshot
}

struct MadarTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MadarWidgetEntry {
        MadarWidgetEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (MadarWidgetEntry) -> Void) {
        let entry = MadarWidgetEntry(date: Date(), snapshot: AppGroupStore.loadSnapshot())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MadarWidgetEntry>) -> Void) {
        let now = Date()
        let entry = MadarWidgetEntry(date: now, snapshot: AppGroupStore.loadSnapshot())
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct MadarDailyWidget: Widget {
    let kind: String = "MadarDailyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MadarTimelineProvider()) { entry in
            MadarWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [
                            Color(red: 0.047, green: 0.125, blue: 0.278),
                            Color(red: 0.024, green: 0.067, blue: 0.141)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("مدار — التركيز والمزاج")
        .description("تابع مستوى طاقتك ومزاجك وأولوياتك اليومية مباشرة من الشاشة الرئيسية أو شاشة القفل.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct MadarWidgetEntryView: View {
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
                    HStack(spacing: 6) {
                        Image(systemName: "scope")
                            .foregroundStyle(gold)
                        Text("بوصلة اليوم — مدار")
                            .font(.caption.bold())
                            .foregroundStyle(gold)
                    }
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
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.15), lineWidth: 6)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(max(entry.snapshot.energyPercent, 0), 100)) / 100.0)
                            .stroke(gold, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Text("\(entry.snapshot.energyPercent)%")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                    .frame(width: 56, height: 56)
                    Text(entry.snapshot.todayMoodLabel)
                        .font(.caption2)
                        .foregroundStyle(gold)
                        .lineLimit(1)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)

        case .accessoryCircular:
            Gauge(value: Double(entry.snapshot.energyPercent), in: 0...100) {
                Text("طاقة")
            } currentValueLabel: {
                Text("\(entry.snapshot.energyPercent)%")
                    .font(.caption2.bold())
            }
            .gaugeStyle(.accessoryCircular)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: "circle.circle.fill")
                    Text("مدار • \(entry.snapshot.energyPercent)%")
                        .font(.caption.bold())
                }
                Text(entry.snapshot.topPriorityTitle)
                    .font(.caption2)
                    .lineLimit(1)
                Text(entry.snapshot.todayMoodLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

        @unknown default:
            EmptyView()
        }
    }
}

struct MadarFocusLiveActivity: Widget {
    private let gold = Color(red: 0.910, green: 0.769, blue: 0.357)
    private let navy = Color(red: 0.047, green: 0.125, blue: 0.278)

    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            HStack(spacing: 14) {
                VStack(alignment: .trailing, spacing: 4) {
                    Text(context.attributes.sessionTitle)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(context.state.phaseLabel)
                        .font(.caption)
                        .foregroundStyle(gold)
                }
                Spacer()
                if context.state.endDate > Date() {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .font(.system(.title2, design: .rounded).monospacedDigit().bold())
                        .foregroundStyle(gold)
                } else {
                    Text("مكتمل")
                        .font(.subheadline.bold())
                        .foregroundStyle(.green)
                }
            }
            .padding(16)
            .environment(\.layoutDirection, .rightToLeft)
            .activityBackgroundTint(navy)
            .activitySystemActionForegroundColor(gold)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(
                        context.attributes.sessionType == "breathing" ? "تنفس" : "تركيز",
                        systemImage: context.attributes.sessionType == "breathing" ? "wind" : "timer"
                    )
                    .font(.caption.bold())
                    .foregroundStyle(gold)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.state.endDate > Date() {
                        Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(.white)
                    } else {
                        Text("تم")
                            .font(.caption.bold())
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        Text(context.attributes.sessionTitle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        ProgressView(value: min(max(context.state.progress, 0), 1))
                            .tint(gold)
                    }
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: context.attributes.sessionType == "breathing" ? "wind" : "scope")
                    .foregroundStyle(gold)
            } compactTrailing: {
                if context.state.endDate > Date() {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .font(.caption2.monospacedDigit().bold())
                        .frame(maxWidth: 44)
                        .foregroundStyle(.white)
                } else {
                    Text("✓")
                        .foregroundStyle(gold)
                }
            } minimal: {
                Image(systemName: "scope")
                    .foregroundStyle(gold)
            }
            .keylineTint(gold)
        }
    }
}
