import SwiftUI

enum PersonalitySubSection: String, CaseIterable, Identifiable {
    case academy = "أكاديمية الفضاء"
    case mbti = "اختبار الشخصية"
    case compass = "بوصلة القرار"
    case poll = "سؤال اليوم"

    var id: String { rawValue }
}

struct PersonalityHubContentView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var section: PersonalitySubSection = .academy

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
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
                                .background(Capsule().fill(isSelected ? palette.accentGold : palette.surfaceElevated))
                                .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }

            ScrollView {
                VStack(spacing: 16) {
                    switch section {
                    case .academy:
                        SpaceAcademyView()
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
}
