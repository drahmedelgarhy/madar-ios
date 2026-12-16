import SwiftUI

struct DailyArticlesSection: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(DailyFeedService.self) private var dailyFeed

    @State private var selectedArticle: MadarFeedArticleItem?

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        let articles = dailyFeed.todayArticles
        if !articles.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("قراءات ومقالات اليوم", systemImage: "newspaper.fill")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)
                    Spacer()
                    Text("تحديث يومي")
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(palette.surfaceElevated))
                        .foregroundStyle(palette.accentGold)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(articles) { article in
                            Button {
                                selectedArticle = article
                                CoreHapticsEngine.shared.playLightTap()
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(article.categoryLabelAr)
                                        .font(.caption2.bold())
                                        .foregroundStyle(palette.accentGold)
                                    Text(article.titleAr)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(palette.textPrimary)
                                        .lineLimit(3)
                                        .multilineTextAlignment(.leading)
                                    Spacer(minLength: 4)
                                    HStack {
                                        Text(article.dateArabic)
                                            .font(.caption2)
                                            .foregroundStyle(palette.textSecondary)
                                        Spacer()
                                        Image(systemName: "arrow.up.left.circle.fill")
                                            .foregroundStyle(palette.accentGold)
                                    }
                                }
                                .padding(14)
                                .frame(width: 260, height: 158, alignment: .topLeading)
                                .background(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .fill(palette.surface)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .strokeBorder(palette.border, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .sheet(item: $selectedArticle) { article in
                ArticleReaderSheet(article: article)
            }
        }
    }
}

struct ArticleReaderSheet: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let article: MadarFeedArticleItem

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(article.categoryLabelAr)
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(palette.surfaceElevated))
                            .foregroundStyle(palette.accentGold)

                        Text(article.titleAr)
                            .font(.title3.bold())
                            .foregroundStyle(palette.textPrimary)

                        Text(article.dateArabic)
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)

                        Text(article.quickAnswerAr)
                            .font(.subheadline)
                            .foregroundStyle(palette.textPrimary)
                            .lineSpacing(5)
                            .madarCard(palette)

                        ForEach(article.sections, id: \.heading) { section in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(section.heading)
                                    .font(.headline)
                                    .foregroundStyle(palette.accentGold)
                                Text(section.body)
                                    .font(.body)
                                    .foregroundStyle(palette.textPrimary)
                                    .lineSpacing(6)
                            }
                            .madarCard(palette)
                        }

                        if !article.actionChecklist.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("خطوات عملية مقترحة", systemImage: "checklist")
                                    .font(.headline)
                                    .foregroundStyle(palette.successGreen)
                                ForEach(article.actionChecklist, id: \.self) { step in
                                    HStack(alignment: .top, spacing: 8) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(palette.successGreen)
                                            .font(.caption)
                                            .padding(.top, 4)
                                        Text(step)
                                            .font(.subheadline)
                                            .foregroundStyle(palette.textPrimary)
                                    }
                                }
                            }
                            .madarCard(palette)
                        }
                    }
                    .padding(16)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .navigationTitle("قراءة اليوم")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
    }
}
