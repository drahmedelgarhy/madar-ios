import SwiftUI

struct MorningRoutineSheet: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let onComplete: (MoodOption, Int, [String]) -> Void

    @State private var step = 1
    @State private var breathSeconds = 20
    @State private var isBreathingRunning = false
    @State private var chosenMood: MoodOption = .calm
    @State private var chosenEnergy: Double = 80
    @State private var p1 = ""
    @State private var p2 = ""
    @State private var p3 = ""

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()
                VStack(spacing: 22) {
                    ProgressView(value: Double(step), total: 3.0)
                        .tint(palette.accentGold)
                        .padding(.horizontal)

                    if step == 1 {
                        VStack(spacing: 18) {
                            Text("الخطوة 1: تهيئة الذهن (20 ثانية)")
                                .font(.title3.bold())
                                .foregroundStyle(palette.textPrimary)
                            Text("خذ نفساً عميقاً وأخرج التوتر قبل فتح أي مهام.")
                                .font(.subheadline)
                                .foregroundStyle(palette.textSecondary)

                            ZStack {
                                Circle()
                                    .stroke(palette.accentGold.opacity(0.25), lineWidth: 10)
                                    .frame(width: 150, height: 150)
                                Text("\(breathSeconds)")
                                    .font(.system(size: 46, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(palette.accentGold)
                            }

                            Button(isBreathingRunning ? "جارٍ التمرين..." : "ابدأ التنفس الآن") {
                                guard !isBreathingRunning else { return }
                                startQuickBreath()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(palette.accentGold)
                            .foregroundStyle(palette.onAccent)
                        }
                    } else if step == 2 {
                        VStack(spacing: 16) {
                            Text("الخطوة 2: كيف حالك الآن؟")
                                .font(.title3.bold())
                                .foregroundStyle(palette.textPrimary)

                            ForEach(MoodOption.allCases) { opt in
                                Button {
                                    chosenMood = opt
                                    CoreHapticsEngine.shared.playLightTap()
                                } label: {
                                    HStack {
                                        Image(systemName: opt.symbol)
                                        Text(opt.label)
                                        Spacer()
                                        if chosenMood == opt {
                                            Image(systemName: "checkmark.circle.fill")
                                        }
                                    }
                                    .padding()
                                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))
                                    .foregroundStyle(chosenMood == opt ? palette.accentGold : palette.textPrimary)
                                }
                                .buttonStyle(.plain)
                            }

                            VStack(alignment: .leading) {
                                Text("الطاقة المتوقعة: \(Int(chosenEnergy))%")
                                    .font(.caption)
                                    .foregroundStyle(palette.textSecondary)
                                Slider(value: $chosenEnergy, in: 20...100, step: 5)
                                    .tint(palette.accentGold)
                            }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("الخطوة 3: أهم 3 أولويات اليوم")
                                .font(.title3.bold())
                                .foregroundStyle(palette.textPrimary)
                            TextField("الأولوية الأولى (الأهم)", text: $p1)
                                .textFieldStyle(.roundedBorder)
                            TextField("الأولوية الثانية", text: $p2)
                                .textFieldStyle(.roundedBorder)
                            TextField("الأولوية الثالثة", text: $p3)
                                .textFieldStyle(.roundedBorder)
                        }
                    }

                    Spacer()

                    HStack {
                        if step > 1 {
                            Button("السابق") { step -= 1 }
                                .foregroundStyle(palette.textSecondary)
                        }
                        Spacer()
                        Button(step < 3 ? "التالي" : "حفظ وبدء اليوم") {
                            if step < 3 {
                                step += 1
                            } else {
                                onComplete(chosenMood, Int(chosenEnergy), [p1, p2, p3])
                                CoreHapticsEngine.shared.playSuccessTap()
                                dismiss()
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(palette.accentGold))
                        .foregroundStyle(palette.onAccent)
                        .fontWeight(.bold)
                    }
                }
                .padding(20)
            }
            .navigationTitle("روتين الصباح")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
    }

    private func startQuickBreath() {
        isBreathingRunning = true
        CoreHapticsEngine.shared.playBreathCue()
        Task {
            while breathSeconds > 0 {
                try? await Task.sleep(for: .seconds(1))
                breathSeconds -= 1
                if breathSeconds % 4 == 0 && breathSeconds > 0 {
                    CoreHapticsEngine.shared.playBreathCue(intensity: 0.5, duration: 0.3)
                }
            }
            isBreathingRunning = false
            CoreHapticsEngine.shared.playSuccessTap()
        }
    }
}
