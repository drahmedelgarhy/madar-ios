import SwiftUI

struct OnboardingFlowView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(MadarEncyclopediaStore.self) private var encyclopedia
    @Environment(\.dismiss) private var dismiss

    @State private var step = 1
    @State private var draftMonth: Int = 1
    @State private var draftDay: Int = 1
    @State private var selectedGoals: Set<String> = ["رفع التركيز العميق", "تنظيم المزاج والطاقة"]
    @State private var isInitializedFromProfile = false

    private var palette: MadarPalette { themeManager.palette }

    private var matchedBirthday: BirthdayProfileItem? {
        let key = String(format: "%02d-%02d", draftMonth, draftDay)
        return encyclopedia.birthdayProfile(mmdd: key)
    }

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
                                birthDateStep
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
                            .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))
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
                                .background(RoundedRectangle(cornerRadius: 14).fill(palette.accentGold))
                                .foregroundStyle(Color.black)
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
                guard !isInitializedFromProfile else { return }
                draftMonth = userProfile.birthMonth
                draftDay = userProfile.birthDay
                selectedGoals = Set(userProfile.focusGoals)
                isInitializedFromProfile = true
            }
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(palette.accentGold.opacity(0.35), lineWidth: 2)
                    .frame(width: 112, height: 112)
                Circle()
                    .fill(palette.surfaceElevated)
                    .frame(width: 92, height: 92)
                Image(systemName: "scope")
                    .font(.system(size: 40))
                    .foregroundStyle(palette.accentGold)
            }
            .padding(.top, 12)

            Text("أهلاً بك في مدار")
                .font(.largeTitle.bold())
                .foregroundStyle(palette.textPrimary)

            Text("مساحتك اليومية للتركيز العميق، تنظيم المزاج، قراءة دليلك الشخصي المتجدد، والمفكرة المحمية بخصوصية كاملة.")
                .font(.body)
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)

            VStack(alignment: .leading, spacing: 12) {
                featureHighlight("sun.max.fill", "متابعة المزاج والأولويات + ويدجت تفاعلي")
                featureHighlight("timer", "مؤقت التركيز على Dynamic Island وجلسات التنفس")
                featureHighlight("calendar.badge.clock", "دليلك الشخصي المتجدد يومياً وموسوعة مواليد 366 يوماً")
                featureHighlight("lock.shield.fill", "مفكرة صوتية بقفل Face ID وموسوعة دلالات الأحلام")
            }
            .madarCard(palette)
        }
    }

    private var birthDateStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("خصّص دليلك الشخصي")
                .font(.title2.bold())
                .foregroundStyle(palette.textPrimary)

            Text("اختر يوم وشهر ميلادك ليُظهر لك مدار ملف شخصيتك من موسوعة الـ 366 يوماً ودليلك اليومي تلقائياً.")
                .font(.subheadline)
                .foregroundStyle(palette.textSecondary)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("الشهر")
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentGold)
                    Picker("الشهر", selection: $draftMonth) {
                        ForEach(1...12, id: \.self) { m in
                            Text(UserProfileStore.arabicMonths[m - 1]).tag(m)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 130)
                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))
                    .onChange(of: draftMonth) { _, newMonth in
                        let maxDay = UserProfileStore.daysCount(forMonth: newMonth)
                        if draftDay > maxDay { draftDay = maxDay }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("اليوم")
                        .font(.caption.bold())
                        .foregroundStyle(palette.accentGold)
                    Picker("اليوم", selection: $draftDay) {
                        ForEach(1...UserProfileStore.daysCount(forMonth: draftMonth), id: \.self) { d in
                            Text("\(d)").tag(d)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 130)
                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.surfaceElevated))
                }
            }

            if let matchedBirthday {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("مواليد \(matchedBirthday.arabicDateLabel)")
                            .font(.headline)
                            .foregroundStyle(palette.accentGold)
                        Spacer()
                        Text(matchedBirthday.signNameAr)
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(palette.surfaceElevated))
                            .foregroundStyle(palette.textPrimary)
                    }
                    Text(matchedBirthday.archetypeTitleAr)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.textPrimary)
                    Text(matchedBirthday.personalitySummaryAr)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .lineSpacing(4)
                }
                .madarCard(palette)
            }
        }
    }

    private var goalsStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ما أولوياتك في مدار؟")
                .font(.title2.bold())
                .foregroundStyle(palette.textPrimary)

            Text("اختر المجالات التي تود التركيز عليها يومياً:")
                .font(.subheadline)
                .foregroundStyle(palette.textSecondary)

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
                            .foregroundStyle(isSelected ? Color.black : palette.accentGold)
                        Text(goal)
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                    )
                    .foregroundStyle(isSelected ? Color.black : palette.textPrimary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func featureHighlight(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(palette.accentGold)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)
            Spacer()
        }
    }

    private func saveAndFinish() {
        userProfile.birthMonth = draftMonth
        userProfile.birthDay = draftDay
        userProfile.focusGoals = Array(selectedGoals)
        userProfile.hasCompletedOnboarding = true
        CoreHapticsEngine.shared.playSuccessTap()
        dismiss()
    }
}
