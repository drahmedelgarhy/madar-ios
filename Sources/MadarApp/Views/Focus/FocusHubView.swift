import SwiftUI

enum FocusSubSection: String, CaseIterable, Identifiable {
    case sleep = "أصوات النوم"
    case pomodoro = "مؤقت التركيز"
    case breathing = "التنفس الموجه"

    var id: String { rawValue }
}

struct FocusHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(MadarNavigationRouter.self) private var router

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        @Bindable var bindRouter = router
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                if bindRouter.focusSection == .sleep {
                    SleepMixerView(selectedSection: $bindRouter.focusSection)
                } else {
                    VStack(spacing: 12) {
                        swissSubSectionSwitcher(selection: $bindRouter.focusSection)
                            .padding(.horizontal, 16)
                            .padding(.top, 10)

                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 16) {
                                switch bindRouter.focusSection {
                                case .sleep:
                                    EmptyView()
                                case .pomodoro:
                                    FocusTimerView()
                                case .breathing:
                                    BreathingStudioView()
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 28)
                        }
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func swissSubSectionSwitcher(selection: Binding<FocusSubSection>) -> some View {
        HStack(spacing: 8) {
            ForEach(FocusSubSection.allCases) { item in
                let isSelected = selection.wrappedValue == item
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selection.wrappedValue = item
                    }
                    CoreHapticsEngine.shared.playLightTap()
                } label: {
                    Text(item.rawValue)
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Capsule().fill(isSelected ? palette.accentGold : palette.surface)
                        )
                        .overlay(
                            Capsule().strokeBorder(palette.border, lineWidth: isSelected ? 0 : 1)
                        )
                        .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
