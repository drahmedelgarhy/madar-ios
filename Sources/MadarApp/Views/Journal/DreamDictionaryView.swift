import SwiftUI

struct DreamDictionaryView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(MadarEncyclopediaStore.self) private var encyclopedia

    let onRecordInJournal: (DreamLibraryItem) -> Void

    @State private var searchText: String = ""
    @State private var selectedLetter: String = "الكل"
    @State private var selectedDream: DreamLibraryItem?

    private var palette: MadarPalette { themeManager.palette }

    private var letters: [String] {
        ["الكل"] + encyclopedia.availableDreamLetters()
    }

    private var results: [DreamLibraryItem] {
        encyclopedia.searchDreams(query: searchText, letter: selectedLetter)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Label("موسوعة دلالات الأحلام", systemImage: "moon.zzz.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Text("دليل تحليلي وتراثي لفهم رموز الأحلام من المنظور النفسي ومؤلفات التراث العربي (ابن سيرين والنابلسي) للتأمل الثقافي فقط.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                TextField("ابحث عن رمز حلم (مثل: البحر، الذهب، الطيران)...", text: $searchText)
                    .textFieldStyle(.plain)
                    .padding(11)
                    .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(letters, id: \.self) { letter in
                            Button {
                                selectedLetter = letter
                                CoreHapticsEngine.shared.playLightTap()
                            } label: {
                                Text(letter)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule().fill(selectedLetter == letter ? palette.accentGold : palette.surfaceElevated)
                                    )
                                    .foregroundStyle(selectedLetter == letter ? Color.black : palette.textPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .madarCard(palette)

            if results.isEmpty {
                Text("لم يتم العثور على رمز مطابق. جرّب كلمة أخرى أو استعرض جميع الحروف.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .padding()
            } else {
                ForEach(results) { dream in
                    Button {
                        selectedDream = dream
                        CoreHapticsEngine.shared.playLightTap()
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(dream.symbolAr)
                                    .font(.headline)
                                    .foregroundStyle(palette.textPrimary)
                                Spacer()
                                Text(dream.categoryAr)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(palette.surfaceElevated))
                                    .foregroundStyle(palette.accentGold)
                            }
                            Text(dream.psychologyAr)
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        .madarCard(palette)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .sheet(item: $selectedDream) { dream in
            DreamDetailSheet(dream: dream) {
                selectedDream = nil
                onRecordInJournal(dream)
            }
        }
    }
}

struct DreamDetailSheet: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let dream: DreamLibraryItem
    let onRecordDream: () -> Void

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text(dream.symbolAr)
                                .font(.title2.bold())
                                .foregroundStyle(palette.textPrimary)
                            Spacer()
                            Text(dream.categoryAr)
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(palette.surfaceElevated))
                                .foregroundStyle(palette.accentGold)
                        }

                        Button {
                            onRecordDream()
                        } label: {
                            Label("دوّن هذا الحلم في المفكرة الآمنة", systemImage: "square.and.pencil")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 12).fill(palette.accentGold))
                                .foregroundStyle(Color.black)
                        }

                        sectionCard("الدلالة النفسية والرمزية", dream.psychologyAr, highlight: true)
                        sectionCard("منظور ابن سيرين التراثي", dream.ibnSirinAr)
                        sectionCard("منظور النابلسي التراثي", dream.nabulsiAr)
                        sectionCard("سياقات مختلفة", """
                        • للعزباء: \(dream.forSingleAr)
                        • للمتزوجة: \(dream.forMarriedAr)
                        • للرجل: \(dream.forManAr)
                        """)
                    }
                    .padding(16)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
            .navigationTitle("دلالات الأحلام")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
    }

    private func sectionCard(_ title: String, _ text: String, highlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundStyle(highlight ? palette.accentGold : palette.accentBlue)
            Text(text)
                .font(.body)
                .foregroundStyle(palette.textPrimary)
                .lineSpacing(5)
        }
        .madarCard(palette)
    }
}
