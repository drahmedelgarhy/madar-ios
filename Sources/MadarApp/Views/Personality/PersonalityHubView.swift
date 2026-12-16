import SwiftUI

enum PersonalitySubSection: String, CaseIterable, Identifiable {
    case birthdays = "مواليد 366"
    case compatibility = "التوافق 144"
    case mbti = "اختبار الشخصية"
    case compass = "بوصلة القرار"
    case poll = "سؤال اليوم"

    var id: String { rawValue }
}

struct PersonalityHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var section: PersonalitySubSection = .birthdays

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(PersonalitySubSection.allCases) { item in
                                let isSelected = section == item
                                Button {
                                    section = item
                                    CoreHapticsEngine.shared.playLightTap()
                                } label: {
                                    Text(item.rawValue)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule().fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                                        )
                                        .foregroundStyle(isSelected ? Color.black : palette.textPrimary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }

                    ScrollView {
                        VStack(spacing: 16) {
                            switch section {
                            case .birthdays:
                                BirthdayEncyclopediaView()
                            case .compatibility:
                                CompatibilityExplorerView()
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
            .navigationTitle("الشخصية والتوافق")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
