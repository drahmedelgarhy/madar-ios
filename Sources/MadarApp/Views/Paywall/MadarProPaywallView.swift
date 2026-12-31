import StoreKit
import SwiftUI

struct MadarProPaywallView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(SleepSoundMixerEngine.self) private var sleepMixer
    @Environment(\.dismiss) private var dismiss

    private var palette: MadarPalette { themeManager.palette }

    private var benefits: [(String, String)] {
        [
            ("تجربة هادئة 100% بدون أي إعلانات في كامل التطبيق", "hand.raised.slash.fill"),
            ("ميكسر أصوات النوم العميق الكامل (\(sleepMixer.tracks.count) صوتاً + دمج غير محدود)", "headphones"),
            ("حفظ خلطات النوم المخصصة ومؤقت التلاشي الهادئ", "bookmark.fill"),
            ("إملاء صوتي عربي غير محدود داخل المفكرة الآمنة", "mic.fill"),
            ("تصدير تقارير المزاج والعادات والرصد بصيغة PDF", "doc.richtext.fill")
        ]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        VStack(spacing: 8) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(palette.accentGold)
                            Text("مدار برو — Madar Pro")
                                .font(.title2.bold())
                                .foregroundStyle(palette.textPrimary)
                            Text("افتح كامل ميكسر أصوات النوم، الإملاء الصوتي غير المحدود، وتقارير الإنجاز الشهرية.")
                                .font(.subheadline)
                                .foregroundStyle(palette.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 8)

                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(benefits, id: \.0) { item in
                                HStack(spacing: 12) {
                                    Image(systemName: item.1)
                                        .foregroundStyle(palette.accentGold)
                                        .frame(width: 24)
                                    Text(item.0)
                                        .font(.subheadline)
                                        .foregroundStyle(palette.textPrimary)
                                    Spacer()
                                }
                            }
                        }
                        .madarCard(palette)

                        if subscriptionManager.isPro {
                            Label("اشتراك مدار برو مفعّل على حسابك", systemImage: "checkmark.seal.fill")
                                .font(.headline)
                                .foregroundStyle(palette.successGreen)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .madarCard(palette)
                        } else if subscriptionManager.products.isEmpty {
                            VStack(spacing: 12) {
                                if subscriptionManager.isLoading {
                                    ProgressView()
                                        .tint(palette.accentGold)
                                    Text("جارٍ تحميل خطط الاشتراك من App Store...")
                                        .font(.caption)
                                        .foregroundStyle(palette.textSecondary)
                                } else {
                                    Text("اضغط لإعادة تحميل خطط الاشتراك من App Store.")
                                        .font(.caption)
                                        .foregroundStyle(palette.textSecondary)
                                    Button("تحديث الباقات") {
                                        Task { await subscriptionManager.loadProducts() }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(palette.accentGold)
                                    .foregroundStyle(palette.onAccent)
                                }
                            }
                            .madarCard(palette)
                        } else {
                            VStack(spacing: 12) {
                                ForEach(subscriptionManager.products, id: \.id) { product in
                                    Button {
                                        Task {
                                            let ok = await subscriptionManager.purchase(product)
                                            if ok { dismiss() }
                                        }
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(product.displayName)
                                                    .font(.headline)
                                                Text(product.description)
                                                    .font(.caption)
                                                    .opacity(0.8)
                                            }
                                            Spacer()
                                            Text(product.displayPrice)
                                                .font(.title3.bold())
                                        }
                                        .padding(16)
                                        .frame(maxWidth: .infinity)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .fill(product.id == SubscriptionManager.yearlyProductID ? palette.accentGold : palette.surfaceElevated)
                                        )
                                        .foregroundStyle(product.id == SubscriptionManager.yearlyProductID ? palette.onAccent : palette.textPrimary)
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(subscriptionManager.isLoading)
                                }
                            }
                        }

                        if let msg = subscriptionManager.statusMessage {
                            Text(msg)
                                .font(.caption)
                                .foregroundStyle(palette.accentGold)
                                .multilineTextAlignment(.center)
                        }

                        Button("استعادة المشتريات") {
                            Task { await subscriptionManager.restorePurchases() }
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.accentGold)

                        VStack(spacing: 6) {
                            Text("يتم تجديد الاشتراك تلقائياً ما لم يتم إلغاؤه قبل 24 ساعة على الأقل من نهاية الفترة الحالية عبر إعدادات حساب Apple ID.")
                                .font(.caption2)
                                .foregroundStyle(palette.textSecondary)
                                .multilineTextAlignment(.center)

                            HStack(spacing: 18) {
                                Link("شروط الاستخدام", destination: URL(string: "https://drahmedelgarhy.github.io/madar-ios/terms.html")!)
                                Link("سياسة الخصوصية", destination: URL(string: "https://drahmedelgarhy.github.io/madar-ios/privacy.html")!)
                            }
                            .font(.caption2.bold())
                            .foregroundStyle(palette.accentBlue)
                        }
                        .padding(.top, 4)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("مدار برو")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
    }
}
