import SwiftUI

struct MadarArticlesView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(MadarArticlesService.self) private var articlesService

    @AppStorage("madar.articles.bookmarks.v1") private var bookmarkedIDsRaw: String = ""
    @State private var selectedCategory: String = "الكل"
    @State private var searchQuery: String = ""
    @State private var activeArticle: MadarArticle?

    private var palette: MadarPalette { themeManager.palette }

    private var dynamicCategories: [String] {
        var result: [String] = ["الكل"]
        for article in articlesService.articles {
            let cat = article.category.trimmingCharacters(in: .whitespacesAndNewlines)
            if !cat.isEmpty && !result.contains(cat) && cat != "المحفوظات" {
                result.append(cat)
            }
        }
        result.append("المحفوظات")
        return result
    }

    private func categoryIcon(for category: String) -> String {
        switch category {
        case "الكل": return "square.grid.2x2.fill"
        case "المحفوظات": return "bookmark.fill"
        case "برجك اليومي وطاقة اليوم": return "sun.and.horizon.fill"
        case "النوم والتركيز": return "moon.zzz.fill"
        case "السماء والفضاء": return "safari.fill"
        case "الكوكبات وتطوير الذات": return "book.pages.fill"
        default:
            return articlesService.articles.first(where: { $0.category == category })?.iconName ?? "sparkles"
        }
    }

    private var bookmarkedIDs: Set<String> {
        Set(bookmarkedIDsRaw.split(separator: ",").map(String.init))
    }

    private var filteredArticles: [MadarArticle] {
        let base: [MadarArticle]
        if selectedCategory == "الكل" {
            base = articlesService.articles
        } else if selectedCategory == "المحفوظات" {
            base = articlesService.articles.filter { bookmarkedIDs.contains($0.id) }
        } else {
            base = articlesService.articles.filter { $0.category == selectedCategory }
        }

        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return base }
        return base.filter {
            $0.title.localizedCaseInsensitiveContains(q)
                || $0.subtitle.localizedCaseInsensitiveContains(q)
                || $0.category.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                // Header & Search Bar
                HStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(palette.textSecondary)
                        TextField("ابحث في مقالات النوم والفلك والكوكبات...", text: $searchQuery)
                            .textFieldStyle(.plain)
                            .foregroundStyle(palette.textPrimary)
                        if !searchQuery.isEmpty {
                            Button {
                                searchQuery = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(palette.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(palette.surface))
                    .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))

                    Button {
                        Task { await articlesService.refresh() }
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        Circle()
                            .fill(palette.surface)
                            .frame(width: 42, height: 42)
                            .overlay(Circle().strokeBorder(palette.border, lineWidth: 1))
                            .overlay {
                                if articlesService.isRefreshing {
                                    ProgressView().scaleEffect(0.8)
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(palette.accentGold)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }

                // Category Pills (Dynamically derived from articles.json for OTA expansion)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(dynamicCategories, id: \.self) { category in
                            let selected = selectedCategory == category
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedCategory = category
                                }
                                CoreHapticsEngine.shared.playLightTap()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: categoryIcon(for: category))
                                        .font(.caption2)
                                    Text(category)
                                        .font(.caption.bold())
                                }
                                .padding(.horizontal, 13)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(selected ? palette.accentGold : palette.surface))
                                .overlay(Capsule().strokeBorder(selected ? palette.accentGold : palette.border, lineWidth: 1))
                                .foregroundStyle(selected ? palette.onAccent : palette.textPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // Featured Editorial Card (when showing all & no search)
                if selectedCategory == "الكل", searchQuery.isEmpty, let hero = filteredArticles.first {
                    Button {
                        activeArticle = hero
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label(hero.category, systemImage: hero.iconName)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(Color.white.opacity(0.18)))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(hero.readingMinutes) د قراءة")
                                    .font(.caption2.bold())
                                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                            }

                            Text(hero.title)
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.leading)

                            Text(hero.subtitle)
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.84))
                                .lineLimit(2)

                            HStack {
                                Text(hero.publishedAt)
                                    .font(.caption2)
                                    .foregroundStyle(Color.white.opacity(0.72))
                                Spacer()
                                MadarCircularArrowBadge(size: 34)
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(palette.heroGradient)
                                .shadow(color: Color(red: 0.031, green: 0.184, blue: 0.231).opacity(0.20), radius: 14, x: 0, y: 6)
                        )
                    }
                    .buttonStyle(.plain)
                }

                MadarBannerAdCard()

                // Articles List
                if filteredArticles.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: selectedCategory == "المحفوظات" ? "bookmark" : "doc.text.magnifyingglass")
                            .font(.title2)
                            .foregroundStyle(palette.textSecondary)
                        Text(selectedCategory == "المحفوظات" ? "لم تحفظ أي مقالات بعد" : "لا توجد مقالات مطابقة للبحث")
                            .font(.subheadline.bold())
                            .foregroundStyle(palette.textPrimary)
                        Text(selectedCategory == "المحفوظات"
                             ? "اضغط على أيقونة الحفظ داخل أي مقال للعودة إليه لاحقاً دون إنترنت."
                             : "جرّب البحث عن النوم، القمر، الكوكبات، أو التنفس.")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .madarCard(palette)
                } else {
                    let listItems = (selectedCategory == "الكل" && searchQuery.isEmpty)
                        ? Array(filteredArticles.dropFirst())
                        : filteredArticles

                    ForEach(listItems) { article in
                        articleRowCard(article)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 28)
        }
        .sheet(item: $activeArticle) { article in
            MadarArticleReaderSheet(
                article: article,
                isBookmarked: bookmarkedIDs.contains(article.id),
                onToggleBookmark: { toggleBookmark(article.id) }
            )
        }
    }

    private func articleRowCard(_ article: MadarArticle) -> some View {
        let saved = bookmarkedIDs.contains(article.id)
        return Button {
            activeArticle = article
            CoreHapticsEngine.shared.playLightTap()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(palette.mintSurface)
                            .frame(width: 34, height: 34)
                        Image(systemName: article.iconName)
                            .font(.caption.bold())
                            .foregroundStyle(palette.accentGold)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(article.category)
                            .font(.caption2.bold())
                            .foregroundStyle(palette.accentBlue)
                        Text("\(article.publishedAt) • \(article.readingMinutes) د قراءة")
                            .font(.system(size: 10))
                            .foregroundStyle(palette.textSecondary)
                    }

                    Spacer()

                    Button {
                        toggleBookmark(article.id)
                    } label: {
                        Image(systemName: saved ? "bookmark.fill" : "bookmark")
                            .font(.subheadline)
                            .foregroundStyle(saved ? palette.accentGold : palette.textSecondary)
                            .padding(6)
                    }
                    .buttonStyle(.plain)
                }

                Text(article.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(palette.textPrimary)
                    .multilineTextAlignment(.leading)

                Text(article.subtitle)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .madarCard(palette, cornerRadius: 22)
        }
        .buttonStyle(.plain)
    }

    private func toggleBookmark(_ id: String) {
        var set = bookmarkedIDs
        if set.contains(id) {
            set.remove(id)
        } else {
            set.insert(id)
        }
        bookmarkedIDsRaw = set.sorted().joined(separator: ",")
        CoreHapticsEngine.shared.playLightTap()
    }
}

struct MadarArticleReaderSheet: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let article: MadarArticle
    let isBookmarked: Bool
    let onToggleBookmark: () -> Void

    @State private var bodyFontSize: CGFloat = 17

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        // Editorial Hero Banner
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label(article.category, systemImage: article.iconName)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(Color.white.opacity(0.18)))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(article.readingMinutes) دقائق قراءة")
                                    .font(.caption.bold())
                                    .foregroundStyle(Color(red: 0.65, green: 0.90, blue: 0.94))
                            }

                            Text(article.title)
                                .font(.title3.bold())
                                .foregroundStyle(.white)

                            Text(article.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(Color.white.opacity(0.86))

                            Text(article.publishedAt)
                                .font(.caption2)
                                .foregroundStyle(Color.white.opacity(0.72))
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 26, style: .continuous)
                                .fill(palette.heroGradient)
                        )

                        // Reader Typography Bar
                        HStack(spacing: 10) {
                            Text("حجم الخط:")
                                .font(.caption.bold())
                                .foregroundStyle(palette.textSecondary)

                            Button {
                                bodyFontSize = max(14, bodyFontSize - 2)
                            } label: {
                                Text("أ-")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(palette.surfaceElevated))
                                    .foregroundStyle(palette.textPrimary)
                            }

                            Button {
                                bodyFontSize = min(24, bodyFontSize + 2)
                            } label: {
                                Text("أ+")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(palette.surfaceElevated))
                                    .foregroundStyle(palette.textPrimary)
                            }

                            Spacer()

                            ShareLink(item: "\(article.title)\n\n\(article.subtitle)\n\n— تطبيق مدار") {
                                Label("مشاركة", systemImage: "square.and.arrow.up")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(palette.accentGold))
                                    .foregroundStyle(palette.onAccent)
                            }
                        }

                        // Article Body Paragraphs
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(article.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                Text(paragraph)
                                    .font(.system(size: bodyFontSize))
                                    .foregroundStyle(palette.textPrimary)
                                    .lineSpacing(8)
                            }
                        }
                        .madarCard(palette)

                        // Practical Takeaways Box
                        if !article.takeaways.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("خلاصة عملية لتطبيقها اليوم", systemImage: "checkmark.seal.fill")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(palette.accentBlue)

                                ForEach(Array(article.takeaways.enumerated()), id: \.offset) { _, tip in
                                    HStack(alignment: .top, spacing: 8) {
                                        Circle()
                                            .fill(palette.accentGold)
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 7)
                                        Text(tip)
                                            .font(.subheadline)
                                            .foregroundStyle(palette.textPrimary)
                                            .lineSpacing(4)
                                    }
                                }
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(palette.mintSurface))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(palette.border, lineWidth: 1))
                        }
                    }
                    .padding(16)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .navigationTitle("مجلة مدار")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onToggleBookmark) {
                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                            .foregroundStyle(palette.accentGold)
                    }
                }
            }
        }
    }
}
