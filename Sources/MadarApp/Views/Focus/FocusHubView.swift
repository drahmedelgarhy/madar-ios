import SwiftUI

enum FocusSubSection: String, CaseIterable, Identifiable {
    case sleep = "أصوات النوم"
    case pomodoro = "مؤقت التركيز"
    case breathing = "التنفس الموجه"

    var id: String { rawValue }
}

struct FocusHubView: View {
    @Environment(ThemeManager.self) private var themeManager
    @State private var section: FocusSubSection = .sleep

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 12) {
                    Picker("القسم", selection: $section) {
                        ForEach(FocusSubSection.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    ScrollView {
                        VStack(spacing: 16) {
                            switch section {
                            case .sleep:
                                SleepMixerView()
                            case .pomodoro:
                                FocusTimerView()
                            case .breathing:
                                BreathingStudioView()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("النوم والتركيز")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
