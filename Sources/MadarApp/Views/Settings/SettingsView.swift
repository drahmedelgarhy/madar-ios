import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(BiometricLockManager.self) private var lockManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(UserProfileStore.self) private var userProfile
    @Environment(DailyFeedService.self) private var dailyFeed
    @Environment(\.modelContext) private var modelContext

    @State private var showPaywall = false
    @State private var showResetAlert = false
    @State private var showEditProfile = false

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        profileCard
                        subscriptionCard
                        themeCard
                        securityCard
                        legalCard
                        resetCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("الإعدادات")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showPaywall) {
                MadarProPaywallView()
            }
            .sheet(isPresented: $showEditProfile) {
                OnboardingFlowView()
            }
            .alert("مسح جميع البيانات المحلية؟", isPresented: $showResetAlert) {
                Button("إلغاء", role: .cancel) {}
                Button("نعم، مسح الكل", role: .destructive) {
                    resetAllLocalData()
                }
            } message: {
                Text("سيتم حذف جميع سجلات المزاج والأولويات والتدوينات المحفوظة على هذا الجهاز نهائياً.")
            }
        }
    }

    private var profileCard: some View {
        let signLabel = MadarEncyclopediaStore.allSignOptions.first(where: { $0.slug == userProfile.selectedSignSlug })?.nameAr ?? "نمط شخصي"
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("ملفك وتاريخ الميلاد", systemImage: "person.crop.circle.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Spacer()
                Text(signLabel)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(palette.surfaceElevated))
                    .foregroundStyle(palette.accentGold)
            }
            Text("تاريخ الميلاد المحفوظ: \(userProfile.birthDay) \(UserProfileStore.arabicMonths[max(0, min(11, userProfile.birthMonth - 1))]) • حالة التغذية اليومية: \(dailyFeed.lastSyncStatus)")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            Button {
                showEditProfile = true
            } label: {
                Text("تعديل تاريخ الميلاد والأهداف")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)
            }
        }
        .madarCard(palette)
    }

    private var subscriptionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("مدار برو (Madar Pro)", systemImage: "crown.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Spacer()
                Text(subscriptionManager.isPro ? "مفعّل" : "الخطة المجانية")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(subscriptionManager.isPro ? palette.successGreen : palette.surfaceElevated))
                    .foregroundStyle(subscriptionManager.isPro ? Color.black : palette.textSecondary)
            }

            Text(subscriptionManager.isPro
                 ? "جميع بيئات الصوت المحيطة، الإملاء الصوتي غير المحدود، وتقارير PDF متاحة لك."
                 : "استمتع بالميزات الأساسية مجاناً، أو قم بالترقية لفتح مكتبة الصوت الكاملة والتقارير الشهرية.")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            HStack(spacing: 10) {
                Button {
                    showPaywall = true
                } label: {
                    Text(subscriptionManager.isPro ? "إدارة الباقة" : "الترقية إلى مدار برو")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.accentGold))
                        .foregroundStyle(Color.black)
                }

                Button("استعادة") {
                    Task { await subscriptionManager.restorePurchases() }
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                .foregroundStyle(palette.textPrimary)
            }
        }
        .madarCard(palette)
    }

    private var themeCard: some View {
        @Bindable var bindTheme = themeManager
        return VStack(alignment: .leading, spacing: 12) {
            Label("مظهر التطبيق", systemImage: "paintpalette.fill")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)

            ForEach(MadarThemeMode.allCases) { mode in
                let isSelected = bindTheme.mode == mode
                Button {
                    bindTheme.mode = mode
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    HStack {
                        Image(systemName: mode.iconName)
                            .foregroundStyle(palette.accentGold)
                            .frame(width: 24)
                        Text(mode.arabicTitle)
                            .font(.subheadline)
                            .foregroundStyle(palette.textPrimary)
                        Spacer()
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(palette.accentGold)
                        }
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                }
                .buttonStyle(.plain)
            }
        }
        .madarCard(palette)
    }

    private var securityCard: some View {
        @Bindable var bindLock = lockManager
        return VStack(alignment: .leading, spacing: 10) {
            Label("الخصوصية والحماية", systemImage: "lock.shield.fill")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)

            Toggle(isOn: $bindLock.isLockEnabled) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("قفل المفكرة بـ \(lockManager.biometricName)")
                        .font(.subheadline)
                        .foregroundStyle(palette.textPrimary)
                    Text("يتطلب التحقق من الهوية عند فتح تبويب المفكرة.")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
            }
            .tint(palette.accentGold)
        }
        .madarCard(palette)
    }

    private var legalCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("معلومات قانونية والدعم", systemImage: "doc.text.fill")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)

            Text("تطبيق «مدار» أداة شخصية لتنظيم اليوم والتركيز والرفاه العام، ولا يقدّم تشخيصاً أو علاجاً طبياً أو نفسياً.")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            Divider().overlay(palette.border)

            Link(destination: URL(string: "https://drahmedelgarhy.github.io/madar-ios/privacy.html")!) {
                HStack {
                    Text("سياسة الخصوصية")
                    Spacer()
                    Image(systemName: "arrow.up.left")
                }
                .font(.subheadline)
                .foregroundStyle(palette.accentBlue)
            }

            Link(destination: URL(string: "https://drahmedelgarhy.github.io/madar-ios/terms.html")!) {
                HStack {
                    Text("شروط الاستخدام")
                    Spacer()
                    Image(systemName: "arrow.up.left")
                }
                .font(.subheadline)
                .foregroundStyle(palette.accentBlue)
            }

            Link(destination: URL(string: "https://drahmedelgarhy.github.io/madar-ios/support.html")!) {
                HStack {
                    Text("الدعم والمساعدة")
                    Spacer()
                    Image(systemName: "arrow.up.left")
                }
                .font(.subheadline)
                .foregroundStyle(palette.accentBlue)
            }
        }
        .madarCard(palette)
    }

    private var resetCard: some View {
        Button {
            showResetAlert = true
        } label: {
            Label("مسح جميع البيانات المحلية", systemImage: "trash")
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.red.opacity(0.16)))
                .foregroundStyle(.red)
        }
    }

    private func resetAllLocalData() {
        try? modelContext.delete(model: MoodEntry.self)
        try? modelContext.delete(model: DailyPriority.self)
        try? modelContext.delete(model: JournalEntry.self)
        try? modelContext.delete(model: PersonalityResult.self)
        try? modelContext.delete(model: PollVoteRecord.self)
        CoreHapticsEngine.shared.playSuccessTap()
    }
}
