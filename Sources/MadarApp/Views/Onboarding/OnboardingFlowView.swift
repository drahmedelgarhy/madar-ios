import SwiftUI

struct OnboardingFlowView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(\.dismiss) private var dismiss

    @State private var step = 1
    @State private var displayName = ""
    @State private var selectedCity = "القاهرة"
    @State private var selectedGoals: Set<String> = ["النوم العميق وأصوات الاسترخاء", "متابعة القمر والظواهر الفلكية"]
    @State private var didInit = false

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 20) {
                    ProgressView(value: Double(step), total: 3.0)
                        .tint(palette.accentGold)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                    ScrollView {
                        VStack(spacing: 20) {
                            if step == 1 {
                                welcomeStep
                            } else if step == 2 {
                                cityStep
                            } else {
                                goalsStep
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    HStack(spacing: 12) {
                        if step > 1 {
                            Button("السابق") {
                                withAnimation { step -= 1 }
                                CoreHapticsEngine.shared.playLightTap()
                            }
                            .font(.subheadline.bold())
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(palette.surfaceElevated))
                            .foregroundStyle(palette.textPrimary)
                        }

                        Button {
                            if step < 3 {
                                withAnimation { step += 1 }
                                CoreHapticsEngine.shared.playLightTap()
                            } else {
                                saveAndFinish()
                            }
                        } label: {
                            Text(step < 3 ? "متابعة" : "ابدأ رحلتك في مدار")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Capsule().fill(palette.accentGold))
                                .foregroundStyle(palette.onAccent)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .toolbar {
                if userProfile.hasCompletedOnboarding {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("إغلاق") { dismiss() }
                    }
                }
            }
            .onAppear {
                guard !didInit else { return }
                displayName = userProfile.displayName
                selectedCity = userProfile.selectedCityName
                selectedGoals = Set(userProfile.focusGoals)
                didInit = true
            }
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(palette.heroGradient)
                    .frame(height: 170)
                VStack(spacing: 10) {
                    MoonDiscView(phaseFraction: AstronomyEngine.lunarTelemetry().phaseFraction, size: 92)
                    Text("مَدار • النسخة 2.2")
                        .font(.caption.bold())
                        .foregroundStyle(Color.white.opacity(0.85))
                }
            }
            .padding(.top, 8)

            Text("أهلاً بك في مدار")
                .font(.largeTitle.bold())
                .foregroundStyle(palette.textPrimary)

            Text("رفيقك اليومي للتركيز العميق، النوم الهادئ بميكسر الأصوات الطبيعية، ومتابعة القمر والظواهر الفلكية العلمية.")
                .font(.body)
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)

            VStack(alignment: .leading, spacing: 12) {
                featureHighlight("sun.and.horizon.fill", "برجك اليومي وطاقة اليوم للـ 12 برجاً مع ويدجت يومي متجدد تلقائياً")
                featureHighlight("moon.fill", "خريطة السماء الليلية وأطوار القمر وصورة NASA اليومية")
                featureHighlight("headphones", "مكتبة \(SleepSoundTrack.library.count) صوتاً استوديو للنوم العميق (الغسالات، بابور الجاز، المطر والبحر)")
                featureHighlight("timer", "مؤقت التركيز على Dynamic Island وجلسات التنفس الموجه")
                featureHighlight("lock.shield.fill", "مفكرة يومية بقفل Face ID وسجل الرصد الليلي وتقارير PDF")
            }
            .madarCard(palette)
        }
    }

    private var cityStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("خصّص تجربتك ومدينتك")
                .font(.title2.bold())
                .foregroundStyle(palette.textPrimary)

            VStack(alignment: .leading, spacing: 6) {
                Text("الاسم المعروض في التحية (اختياري)")
                    .font(.caption.bold())
                    .foregroundStyle(palette.textSecondary)
                TextField("مثلاً: أحمد", text: $displayName)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(palette.surface))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
                    .foregroundStyle(palette.textPrimary)
            }

            Text("اختر مدينتك لخريطة السماء")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)

            Text("تساعدنا مدينتك في عرض عنوان لوحة الرصد الفلكية ومواعيد الظواهر السماوية بشكل منظم.")
                .font(.subheadline)
                .foregroundStyle(palette.textSecondary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(UserProfileStore.availableCities, id: \.self) { city in
                    let active = selectedCity == city
                    Button {
                        selectedCity = city
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Text(city)
                            .font(.subheadline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(active ? palette.accentGold : palette.surface))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
                            .foregroundStyle(active ? palette.onAccent : palette.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var goalsStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ما أولوياتك في مدار؟")
                .font(.title2.bold())
                .foregroundStyle(palette.textPrimary)

            ForEach(UserProfileStore.availableGoals, id: \.self) { goal in
                let isSelected = selectedGoals.contains(goal)
                Button {
                    if isSelected {
                        selectedGoals.remove(goal)
                    } else {
                        selectedGoals.insert(goal)
                    }
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    HStack {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(isSelected ? palette.onAccent : palette.accentGold)
                        Text(goal)
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(isSelected ? palette.accentGold : palette.surface))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
                    .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func featureHighlight(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(palette.mintSurface)
                    .frame(width: 34, height: 34)
                Image(systemName: symbol)
                    .font(.subheadline)
                    .foregroundStyle(palette.accentGold)
            }
            Text(text)
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)
            Spacer()
        }
    }

    private func saveAndFinish() {
        userProfile.displayName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        userProfile.selectedCityName = selectedCity
        userProfile.focusGoals = Array(selectedGoals)
        userProfile.hasCompletedOnboarding = true
        CoreHapticsEngine.shared.playSuccessTap()
        dismiss()
    }
}
