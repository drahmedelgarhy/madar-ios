import SwiftUI

enum BreathingPattern: String, CaseIterable, Identifiable {
    case calm478 = "تهدئة الأعصاب (4-7-8)"
    case box4444 = "توازن التركيز (4-4-4-4)"

    var id: String { rawValue }

    var phases: [(label: String, seconds: Int, scale: CGFloat)] {
        switch self {
        case .calm478:
            return [("شهيق هادئ", 4, 1.0), ("حبس النَفَس", 7, 1.0), ("زفير بطيء", 8, 0.56)]
        case .box4444:
            return [("شهيق عميق", 4, 1.0), ("ثبات", 4, 1.0), ("زفير مريح", 4, 0.56), ("سكون", 4, 0.56)]
        }
    }
}

struct BreathingStudioView: View {
    @Environment(ThemeManager.self) private var themeManager

    @State private var pattern: BreathingPattern = .calm478
    @State private var isRunning: Bool = false
    @State private var currentPhaseLabel: String = "استعد للتنفس الموجه"
    @State private var countdown: Int = 4
    @State private var circleScale: CGFloat = 0.62
    @State private var completedCycles: Int = 0
    @State private var breathTask: Task<Void, Never>?

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Label("تمارين التنفس والاهتزاز التفاعلي", systemImage: "wind")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Text("يتزامن إيقاع الدائرة مع اهتزازات CoreHaptics الهادئة لتوجيه الشهيق والزفير دون الحاجة للنظر للشاشة.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                Picker("النمط", selection: $pattern) {
                    ForEach(BreathingPattern.allCases) { p in
                        Text(p.rawValue).tag(p)
                    }
                }
                .pickerStyle(.segmented)
                .disabled(isRunning)
            }
            .madarCard(palette)

            ZStack {
                Circle()
                    .fill(palette.accentGold.opacity(0.14))
                    .frame(width: 240, height: 240)
                    .scaleEffect(circleScale)

                Circle()
                    .stroke(palette.accentGold, lineWidth: 4)
                    .frame(width: 220, height: 220)
                    .scaleEffect(circleScale)

                VStack(spacing: 6) {
                    Text(currentPhaseLabel)
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    if isRunning {
                        Text("\(countdown)")
                            .font(.system(size: 40, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundStyle(palette.accentGold)
                    } else {
                        Text("دورات مكتملة: \(completedCycles)")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    }
                }
            }
            .frame(height: 250)

            Button {
                if isRunning {
                    stopBreathing()
                } else {
                    startBreathing()
                }
            } label: {
                Label(isRunning ? "إيقاف التمرين" : "بدء جلسة التنفس", systemImage: isRunning ? "pause.fill" : "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(isRunning ? palette.surfaceElevated : palette.accentGold))
                    .foregroundStyle(isRunning ? palette.textPrimary : palette.onAccent)
            }
        }
        .onDisappear {
            stopBreathing()
        }
    }

    private func startBreathing() {
        isRunning = true
        breathTask?.cancel()
        breathTask = Task {
            let phases = pattern.phases
            while !Task.isCancelled {
                for phase in phases {
                    guard !Task.isCancelled else { return }
                    currentPhaseLabel = phase.label
                    countdown = phase.seconds
                    CoreHapticsEngine.shared.playBreathCue(intensity: 0.72, sharpness: 0.25, duration: 0.5)
                    withAnimation(.easeInOut(duration: TimeInterval(phase.seconds))) {
                        circleScale = phase.scale
                    }
                    for _ in 0..<phase.seconds {
                        try? await Task.sleep(for: .seconds(1))
                        guard !Task.isCancelled else { return }
                        countdown = max(1, countdown - 1)
                    }
                }
                completedCycles += 1
            }
        }
    }

    private func stopBreathing() {
        breathTask?.cancel()
        breathTask = nil
        isRunning = false
        currentPhaseLabel = "استعد للتنفس الموجه"
        withAnimation(.easeOut(duration: 0.4)) {
            circleScale = 0.62
        }
    }
}
