import SwiftUI

struct SpaceAcademyLesson: Identifiable {
    let id: String
    let title: String
    let summary: String
    let body: String
}

struct SpaceQuizQuestion: Identifiable {
    let id: Int
    let question: String
    let options: [String]
    let correctIndex: Int
}

struct SpaceAcademyView: View {
    @Environment(ThemeManager.self) private var themeManager
    @AppStorage("madar.academy.completed_ids") private var completedRaw: String = ""
    @AppStorage("madar.academy.best_quiz_score") private var bestQuizScore: Int = 0

    @State private var selectedLesson: SpaceAcademyLesson?
    @State private var quizAnswers: [Int: Int] = [:]
    @State private var showQuizResult = false

    private var palette: MadarPalette { themeManager.palette }

    private var completedIDs: Set<String> {
        Set(completedRaw.split(separator: ",").map(String.init))
    }

    static let lessons: [SpaceAcademyLesson] = [
        SpaceAcademyLesson(
            id: "moon-phases",
            title: "1. كيف تتكوّن أطوار القمر؟",
            summary: "رحلة الإضاءة من المحاق إلى البدر كل 29.5 يوماً.",
            body: "لا يُصدر القمر ضوءاً من نفسه بل يعكس ضوء الشمس. ومع دورانه حول الأرض تتغير الزاوية التي نرى منها نصفه المضيء، فينتقل من المحاق إلى الهلال والتربيع الأول والأحدب حتى البدر المكتمل ثم يعود للتناقص."
        ),
        SpaceAcademyLesson(
            id: "rocky-vs-gas",
            title: "2. الكواكب الصخرية مقابل الغازية",
            summary: "الفرق العلمي بين الأرض والمريخ والمشتري وزحل.",
            body: "الكواكب الأربعة الداخلية (عطارد، الزهرة، الأرض، المريخ) صخرية صغيرة وكثيفة ولها سطح صلب، بينما الكواكب الخارجية (المشتري، زحل، أورانوس، نبتون) عملاقة غازية أو جليدية بدون سطح صلب."
        ),
        SpaceAcademyLesson(
            id: "eclipse-difference",
            title: "3. الفرق بين الكسوف والخسوف",
            summary: "متى يحجب القمر الشمس ومتى يقع القمر في ظل الأرض؟",
            body: "يحدث كسوف الشمس نهاراً عند المحاق عندما يقف القمر بين الأرض والشمس، أما خسوف القمر فيحدث ليلاً عند البدر عندما تقع الأرض بين الشمس والقمر."
        ),
        SpaceAcademyLesson(
            id: "light-year",
            title: "4. ما هي السنة الضوئية؟",
            summary: "وحدة قياس للمسافات الكونية وليست للزمن.",
            body: "السنة الضوئية هي المسافة التي يقطعها الضوء في سنة أرضية كاملة بسرعة تقارب 300 ألف كم/ثانية، أي ما يعادل نحو 9.46 تريليون كيلومتر."
        )
    ]

    static let quiz: [SpaceQuizQuestion] = [
        SpaceQuizQuestion(id: 1, question: "كم مدة الدورة القمرية بين محاقين تقريباً؟", options: ["14 يوماً", "29.5 يوماً", "45 يوماً"], correctIndex: 1),
        SpaceQuizQuestion(id: 2, question: "أي من الكواكب التالية يُعد غازياً عملاقاً؟", options: ["المريخ", "الزهرة", "المشتري"], correctIndex: 2),
        SpaceQuizQuestion(id: 3, question: "متى يحدث خسوف القمر؟", options: ["عند البدر", "عند المحاق", "عند التربيع الأول"], correctIndex: 0),
        SpaceQuizQuestion(id: 4, question: "السنة الضوئية تقيس:", options: ["الزمن", "المسافة", "درجة الحرارة"], correctIndex: 1),
        SpaceQuizQuestion(id: 5, question: "ألمع كوكب في السماء بعد القمر هو:", options: ["عطارد", "الزهرة", "نبتون"], correctIndex: 1)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("أكاديمية الفضاء المصغّرة", systemImage: "graduationcap.fill")
                        .font(.headline)
                        .foregroundStyle(palette.accentGold)
                    Spacer()
                    Text("\(completedIDs.count)/\(Self.lessons.count) دروس")
                        .font(.caption.bold())
                        .foregroundStyle(palette.successGreen)
                }
                ProgressView(value: Double(completedIDs.count), total: Double(Self.lessons.count))
                    .tint(palette.accentGold)
                Text("أفضل نتيجة في الاختبار الفلكي: \(bestQuizScore)/\(Self.quiz.count)")
                    .font(.caption2)
                    .foregroundStyle(palette.textSecondary)
            }
            .madarCard(palette)

            ForEach(Self.lessons) { lesson in
                let done = completedIDs.contains(lesson.id)
                Button {
                    selectedLesson = lesson
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(lesson.title)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.textPrimary)
                            Text(lesson.summary)
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                        }
                        Spacer()
                        Image(systemName: done ? "checkmark.circle.fill" : "chevron.left")
                            .foregroundStyle(done ? palette.successGreen : palette.accentGold)
                    }
                    .madarCard(palette)
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("اختبار سريع (5 أسئلة فلكية)")
                    .font(.headline)
                    .foregroundStyle(palette.accentBlue)

                ForEach(Self.quiz) { q in
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(q.id). \(q.question)")
                            .font(.caption.bold())
                            .foregroundStyle(palette.textPrimary)
                        HStack(spacing: 8) {
                            ForEach(Array(q.options.enumerated()), id: \.offset) { idx, opt in
                                let picked = quizAnswers[q.id] == idx
                                Button(opt) {
                                    quizAnswers[q.id] = idx
                                    CoreHapticsEngine.shared.playLightTap()
                                }
                                .font(.caption2.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(picked ? palette.accentGold : palette.surfaceElevated))
                                .foregroundStyle(picked ? palette.onAccent : palette.textPrimary)
                            }
                        }
                    }
                }

                Button("احسب نتيجتي") {
                    let score = Self.quiz.filter { quizAnswers[$0.id] == $0.correctIndex }.count
                    if score > bestQuizScore { bestQuizScore = score }
                    showQuizResult = true
                    CoreHapticsEngine.shared.playSuccessTap()
                }
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.accentGold))
                .foregroundStyle(palette.onAccent)

                if showQuizResult {
                    let score = Self.quiz.filter { quizAnswers[$0.id] == $0.correctIndex }.count
                    Text("نتيجتك: \(score) من \(Self.quiz.count) — ممتاز!")
                        .font(.subheadline.bold())
                        .foregroundStyle(palette.successGreen)
                }
            }
            .madarCard(palette)
        }
        .sheet(item: $selectedLesson) { lesson in
            NavigationStack {
                ZStack {
                    palette.backgroundGradient.ignoresSafeArea()
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(lesson.title)
                                .font(.title3.bold())
                                .foregroundStyle(palette.accentGold)
                            Text(lesson.body)
                                .font(.body)
                                .foregroundStyle(palette.textPrimary)
                                .lineSpacing(6)
                            Button("تحديد الدرس كمكتمل ✓") {
                                var s = completedIDs
                                s.insert(lesson.id)
                                completedRaw = s.joined(separator: ",")
                                selectedLesson = nil
                                CoreHapticsEngine.shared.playSuccessTap()
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(palette.accentGold))
                            .foregroundStyle(palette.onAccent)
                        }
                        .padding(20)
                    }
                }
                .environment(\.layoutDirection, .rightToLeft)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("إغلاق") { selectedLesson = nil }
                    }
                }
            }
        }
    }
}
