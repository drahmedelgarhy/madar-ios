import ActivityKit
import SwiftUI

struct FocusTimerView: View {
    @Environment(ThemeManager.self) private var themeManager

    @State private var selectedMinutes: Int = 25
    @State private var remainingSeconds: Int = 25 * 60
    @State private var isRunning: Bool = false
    @State private var sessionLabel: String = "جلسة عمل عميق"
    @State private var timerTask: Task<Void, Never>?
    @State private var currentActivity: Activity<FocusActivityAttributes>?
    @State private var liveActivityStatusNote: String?

    private var palette: MadarPalette { themeManager.palette }
    private let durations = [15, 25, 45, 60]

    private var progress: Double {
        let total = max(1, selectedMinutes * 60)
        return 1.0 - (Double(remainingSeconds) / Double(total))
    }

    var body: some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Label("مؤقت التركيز والأنشطة الحية", systemImage: "timer")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Text("يظهر العداد على شاشة القفل وDynamic Island تلقائياً أثناء جلسة التركيز.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                TextField("عنوان الجلسة (مثلاً: إنهاء العرض)", text: $sessionLabel)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)
                    .disabled(isRunning)
            }
            .madarCard(palette)

            ZStack {
                Circle()
                    .stroke(palette.surfaceElevated, lineWidth: 14)
                    .frame(width: 220, height: 220)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(palette.accentGold, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 220, height: 220)
                    .animation(.easeInOut(duration: 0.35), value: progress)

                VStack(spacing: 6) {
                    Text(formattedTime(remainingSeconds))
                        .font(.system(size: 46, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(palette.textPrimary)
                    Text(isRunning ? "التركيز نشط" : "جاهز للبدء")
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentGold)
                }
            }
            .padding(.vertical, 8)

            HStack(spacing: 10) {
                ForEach(durations, id: \.self) { mins in
                    Button {
                        guard !isRunning else { return }
                        selectedMinutes = mins
                        remainingSeconds = mins * 60
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Text("\(mins) د")
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedMinutes == mins ? palette.accentGold : palette.surfaceElevated)
                            )
                            .foregroundStyle(selectedMinutes == mins ? palette.onAccent : palette.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 12) {
                Button {
                    if isRunning {
                        stopSession()
                    } else {
                        startSession()
                    }
                } label: {
                    Label(isRunning ? "إنهاء الجلسة" : "بدء التركيز العميق", systemImage: isRunning ? "stop.fill" : "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(isRunning ? Color.red.opacity(0.85) : palette.accentGold))
                        .foregroundStyle(isRunning ? Color.white : palette.onAccent)
                }
            }

            if let liveActivityStatusNote {
                Text(liveActivityStatusNote)
                    .font(.caption2)
                    .foregroundStyle(palette.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .onDisappear {
            if !isRunning {
                timerTask?.cancel()
            }
        }
    }

    private func startSession() {
        remainingSeconds = selectedMinutes * 60
        isRunning = true
        CoreHapticsEngine.shared.playSuccessTap()
        startLiveActivity()

        timerTask?.cancel()
        timerTask = Task {
            while remainingSeconds > 0 && !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                remainingSeconds -= 1
                if remainingSeconds % 15 == 0 {
                    await updateLiveActivity()
                }
            }
            if !Task.isCancelled {
                isRunning = false
                CoreHapticsEngine.shared.playSuccessTap()
                await endLiveActivity(completed: true)
            }
        }
    }

    private func stopSession() {
        timerTask?.cancel()
        isRunning = false
        remainingSeconds = selectedMinutes * 60
        Task {
            await endLiveActivity(completed: false)
        }
    }

    private func startLiveActivity() {
        let authInfo = ActivityAuthorizationInfo()
        guard authInfo.areActivitiesEnabled else {
            liveActivityStatusNote = "ملاحظة: الأنشطة الحية معطلة من إعدادات الجهاز؛ سيعمل المؤقت داخل التطبيق."
            return
        }

        let cleanTitle = sessionLabel.trimmingCharacters(in: .whitespacesAndNewlines)
        let attributes = FocusActivityAttributes(
            sessionTitle: cleanTitle.isEmpty ? "جلسة تركيز مدار" : cleanTitle,
            sessionType: "focus",
            totalSeconds: selectedMinutes * 60
        )
        let state = FocusActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(TimeInterval(remainingSeconds)),
            phaseLabel: "جلسة تركيز نشطة",
            progress: 0.02
        )
        do {
            currentActivity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
            liveActivityStatusNote = "تم تفعيل النشاط الحي على شاشة القفل وDynamic Island."
        } catch {
            liveActivityStatusNote = "يعمل المؤقت محلياً داخل التطبيق."
        }
    }

    private func updateLiveActivity() async {
        guard let currentActivity else { return }
        let state = FocusActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(TimeInterval(remainingSeconds)),
            phaseLabel: "جلسة تركيز نشطة",
            progress: progress
        )
        await currentActivity.update(ActivityContent(state: state, staleDate: nil))
    }

    private func endLiveActivity(completed: Bool) async {
        guard let currentActivity else { return }
        let finalState = FocusActivityAttributes.ContentState(
            endDate: Date(),
            phaseLabel: completed ? "اكتملت الجلسة بنجاح" : "تم إيقاف الجلسة",
            progress: completed ? 1.0 : progress
        )
        await currentActivity.end(ActivityContent(state: finalState, staleDate: nil), dismissalPolicy: .immediate)
        self.currentActivity = nil
    }

    private func formattedTime(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
