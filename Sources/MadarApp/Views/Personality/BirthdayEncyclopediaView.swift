import SwiftUI

struct BirthdayEncyclopediaView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(MadarEncyclopediaStore.self) private var encyclopedia

    @State private var selectedMonth: Int = 1
    @State private var selectedDay: Int = 1
    @State private var initialized = false

    private var palette: MadarPalette { themeManager.palette }

    private var activeProfile: BirthdayProfileItem? {
        let key = String(format: "%02d-%02d", selectedMonth, selectedDay)
        return encyclopedia.birthdayProfile(mmdd: key)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Label("موسوعة مواليد الأيام الـ 366", systemImage: "calendar.badge.clock")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Text("استكشف السمات الثقافية، نقاط القوة المهنية، وأسلوب العلاقات لكل يوم من أيام السنة.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                HStack(spacing: 8) {
                    Button {
                        selectedMonth = userProfile.birthMonth
                        selectedDay = userProfile.birthDay
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Text("تاريخ ميلادي")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(palette.accentGold))
                            .foregroundStyle(Color.black)
                    }

                    Button {
                        let cal = Calendar(identifier: .gregorian)
                        let now = Date()
                        selectedMonth = cal.component(.month, from: now)
                        selectedDay = cal.component(.day, from: now)
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Text("مواليد اليوم")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(palette.surfaceElevated))
                            .foregroundStyle(palette.textPrimary)
                    }
                }

                HStack(spacing: 12) {
                    Picker("الشهر", selection: $selectedMonth) {
                        ForEach(1...12, id: \.self) { m in
                            Text(UserProfileStore.arabicMonths[m - 1]).tag(m)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(palette.accentGold)
                    .onChange(of: selectedMonth) { _, newMonth in
                        let maxDay = UserProfileStore.daysCount(forMonth: newMonth)
                        if selectedDay > maxDay { selectedDay = maxDay }
                    }

                    Picker("اليوم", selection: $selectedDay) {
                        ForEach(1...UserProfileStore.daysCount(forMonth: selectedMonth), id: \.self) { d in
                            Text("\(d)").tag(d)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(palette.accentGold)
                }
            }
            .madarCard(palette)

            if let profile = activeProfile {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("مواليد \(profile.arabicDateLabel)")
                                .font(.title3.bold())
                                .foregroundStyle(palette.textPrimary)
                            Text(profile.archetypeTitleAr)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentGold)
                        }
                        Spacer()
                        Text(profile.signNameAr)
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(palette.surfaceElevated))
                            .foregroundStyle(palette.accentGold)
                    }

                    Text(profile.personalitySummaryAr)
                        .font(.subheadline)
                        .foregroundStyle(palette.textPrimary)
                        .lineSpacing(5)

                    Divider().overlay(palette.border)

                    detailBlock(title: "في العمل والنجاح", text: profile.careerStrengthAr)
                    detailBlock(title: "في التواصل والعلاقات", text: profile.loveStyleAr)
                    detailBlock(title: "مبدأ الحياة • الحجر المميز: \(profile.luckyStoneAr)", text: profile.lifeThemeAr)
                }
                .madarCard(palette)
            }
        }
        .onAppear {
            guard !initialized else { return }
            selectedMonth = userProfile.birthMonth
            selectedDay = userProfile.birthDay
            initialized = true
        }
    }

    private func detailBlock(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(palette.accentGold)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(palette.textSecondary)
                .lineSpacing(4)
        }
    }
}
