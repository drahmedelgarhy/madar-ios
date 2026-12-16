import SwiftUI

enum PersonalitySubSection: String, CaseIterable, Identifiable {
    case mbti = "اختبار الشخصية"
    case compass = "بوصلة القرار"
    case poll = "سؤال اليوم"

    var id: String { rawValue }
}

struct PersonalityHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var section: PersonalitySubSection = .mbti

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    Picker("القسم", selection: $section) {
                        ForEach(PersonalitySubSection.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    ScrollView {
                        VStack(spacing: 16) {
                            switch section {
                            case .mbti:
                                MBTIAssessmentView()
                            case .compass:
                                DecisionCompassView()
                            case .poll:
                                DailyPollView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("الشخصية والقرار")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
