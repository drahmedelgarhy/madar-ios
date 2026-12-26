import SwiftData
import SwiftUI

struct MBTIProfile {
    let code: String
    let title: String
    let workRhythm: String
    let communicationTip: String
    let stressReset: String
}

enum MBTIData {
    struct Question: Identifiable {
        let id: Int
        let text: String
        let optionA: String
        let optionB: String
        let traitA: String // E, S, T, J
        let traitB: String // I, N, F, P
    }

    static let questions: [Question] = [
        Question(id: 1, text: "بعد أسبوع عمل مزدحم، كيف تستعيد طاقتك بشكل أسرع؟", optionA: "اللقاء بالأصدقاء وتبادل الأحاديث", optionB: "الهدوء والانفراد مع كتاب أو هواية", traitA: "E", traitB: "I"),
        Question(id: 2, text: "عند دخول اجتماع جديد:", optionA: "تبادر بالحوار وطرح الأفكار بصوت عالٍ", optionB: "تستمع أولاً وتكوّن رأيك قبل الحديث", traitA: "E", traitB: "I"),
        Question(id: 3, text: "تفضل في بيئة العمل اليومية:", optionA: "العمل ضمن فريق حيوي وتفاعل مستمر", optionB: "مساحة هادئة للتركيز العميق المنفرد", traitA: "E", traitB: "I"),
        Question(id: 4, text: "عند دراسة مشروع جديد، ما الذي يجذب انتباهك أولاً؟", optionA: "الحقائق العملية والأرقام والخطوات الواضحة", optionB: "الرؤية الكبيرة والاحتمالات المستقبلية", traitA: "S", traitB: "N"),
        Question(id: 5, text: "تثق أكثر في القرارات المبنية على:", optionA: "التجربة المباشرة وما ثبت نجاحه واقعياً", optionB: "الربط بين الأفكار واكتشاف أنماط جديدة", traitA: "S", traitB: "N"),
        Question(id: 6, text: "أثناء شرح فكرة لزميل:", optionA: "تستخدم أمثلة ملموسة وتفاصيل دقيقة", optionB: "تشرح المفهوم العام والهدف النهائي", traitA: "S", traitB: "N"),
        Question(id: 7, text: "عند اتخاذ قرار مهم في العمل:", optionA: "تعتمد على المنطق الموضوعي والنتائج القابلة للقياس", optionB: "تراعي أثر القرار على مشاعر الفريق والقيم", traitA: "T", traitB: "F"),
        Question(id: 8, text: "إذا اختلفت في الرأي مع زميل عمل:", optionA: "تناقش الحجج بمباشرة وصراحة مهنية", optionB: "تحرص على صياغة لطيفة تحفظ الود أولاً", traitA: "T", traitB: "F"),
        Question(id: 9, text: "ما الذي يمنحك شعور الرضا الأكبر عند الإنجاز؟", optionA: "حل مشكلة معقدة بكفاءة عالية", optionB: "مساعدة شخص آخر أو تحسين حياة المحيطين", traitA: "T", traitB: "F"),
        Question(id: 10, text: "أسلوبك المعتاد في تنظيم مهامك:", optionA: "جدول واضح وقائمة مهام محددة مسبقاً", optionB: "مرونة عالية والتعامل مع الأولويات حسب تدفق اليوم", traitA: "J", traitB: "P"),
        Question(id: 11, text: "قبل موعد تسليم مهم:", optionA: "تنهي العمل مبكراً لتشعر بالاطمئنان", optionB: "تتحفز طاقتك أكثر مع اقتراب الموعد مع ترك مساحة للتعديل", traitA: "J", traitB: "P"),
        Question(id: 12, text: "عند التخطيط لإجازة قصيرة:", optionA: "تحجز وتحدد الجدول والأماكن قبل السفر", optionB: "تضع خطوطاً عامة وتترك مجالاً للمفاجآت", traitA: "J", traitB: "P")
    ]

    static func profile(for code: String) -> MBTIProfile {
        profiles[code] ?? MBTIProfile(
            code: code,
            title: "نمط متوازن ومرن",
            workRhythm: "تجمع بين التخطيط العملي والمرونة في التكيف مع المتغيرات اليومية.",
            communicationTip: "الوضوح اللطيف وتحديد التوقعات مسبقاً يضاعف نجاح تعاونك مع الآخرين.",
            stressReset: "خصص 15 دقيقة يومياً للمشي أو التنفس الهادئ بعيداً عن الإشعارات."
        )
    }

    static let allCodes = [
        "INTJ", "INTP", "ENTJ", "ENTP",
        "INFJ", "INFP", "ENFJ", "ENFP",
        "ISTJ", "ISFJ", "ESTJ", "ESFJ",
        "ISTP", "ISFP", "ESTP", "ESFP"
    ]

    static let profiles: [String: MBTIProfile] = [
        "INTJ": MBTIProfile(code: "INTJ", title: "المخطط الاستراتيجي", workRhythm: "يبدع في الجلسات العميقة الصامتة وبناء الأنظمة بعيدة المدى.", communicationTip: "يفضل الاختصار المنطقي وطرح الهدف مباشرة قبل التفاصيل.", stressReset: "إغلاق التنبيهات والمشي الهادئ لاستعادة وضوح الذهن."),
        "INTP": MBTIProfile(code: "INTP", title: "المحلل المفكر", workRhythm: "يتألق في تحليل المشكلات المعقدة واكتشاف الحلول غير التقليدية.", communicationTip: "امنحه مساحة للأسئلة التحليلية ولا تستعجله في الجواب.", stressReset: "تدوين الأفكار المشتتة في المفكرة لإراحة الذهن."),
        "ENTJ": MBTIProfile(code: "ENTJ", title: "القائد المنجز", workRhythm: "يتحرك بوضوح نحو الأهداف الصعبة وينظم الأولويات بكفاءة.", communicationTip: "يرحب بالصراحة والحلول العملية بدلاً من المقدمات الطويلة.", stressReset: "فصل وقت الراحة عن العمل بجدول صريح."),
        "ENTP": MBTIProfile(code: "ENTP", title: "المبتكر المحاور", workRhythm: "يحتاج مشاريع متنوعة وتحديات فكرية تحافظ على حماسه.", communicationTip: "العصف الذهني المفتوح هو أسرع بوابة لكسب تفاعله.", stressReset: "حصر المهام في أولويتين فقط عند الشعور بالتشتت."),
        "INFJ": MBTIProfile(code: "INFJ", title: "المُلهم المتأمل", workRhythm: "يعمل بأفضل أداء عندما يشعر بمعنى ورسالة خلف مهمته.", communicationTip: "يفضل الحوار الصادق الهادئ في جلسات فردية بعيدة عن الضجيج.", stressReset: "الكتابة اليومية في المفكرة مع صوت المطر أو البحر."),
        "INFP": MBTIProfile(code: "INFP", title: "المبدع المتعاطف", workRhythm: "ينجز بسلاسة في بيئة مرنة تحترم قيمه وإيقاعه الداخلي.", communicationTip: "التقدير الشخصي واللطف يفتحان له باب الحوار المثمر.", stressReset: "ممارسة تمرين تنفس هادئ والابتعاد عن النقد الذاتي."),
        "ENFJ": MBTIProfile(code: "ENFJ", title: "المنسق الداعم", workRhythm: "يستمد طاقته من تنظيم العمل الجماعي وتحفيز من حوله.", communicationTip: "يهتم ببناء الثقة؛ شاركه أثر التعاون على الفريق.", stressReset: "تخصيص ساعة لنفسك فقط دون الالتزام بإسعاد الجميع."),
        "ENFP": MBTIProfile(code: "ENFP", title: "المبادر المتفائل", workRhythm: "يتدفق إبداعه في البدايات؛ تساعده قائمة 3 مهام على إنهاء المشاريع.", communicationTip: "الحماس والمرونة يجعلان التواصل معه سلساً ومنتجاً.", stressReset: "تفريغ الأفكار صوتياً في المفكرة ثم اختيار خطوة واحدة."),
        "ISTJ": MBTIProfile(code: "ISTJ", title: "المنضبط الموثوق", workRhythm: "يتفوق عبر الجداول الواضحة والإنجاز المنهجي الهادئ.", communicationTip: "الحقائق الدقيقة والالتزام بالمواعيد هما مفتاح احترامه.", stressReset: "أخذ استراحات مجدولة بانتظام قبل تراكم التعب."),
        "ISFJ": MBTIProfile(code: "ISFJ", title: "الراعي العملي", workRhythm: "يحافظ على استقرار التفاصيل اليومية ويدعم محيطه بصمت.", communicationTip: "الوضوح اللطيف والامتنان الصادق يعززان علاقته بك.", stressReset: "تعلم قول لا برفق للمهام الإضافية غير الضرورية."),
        "ESTJ": MBTIProfile(code: "ESTJ", title: "المنظم التنفيذي", workRhythm: "يجيد تحويل الخطط إلى نتائج ملموسة وجدول زمني محكم.", communicationTip: "التقارير المرتبة والالتزام بالخطة أسرع لغة للتفاهم معه.", stressReset: "رياضة خفيفة أو مشي مسائي لتفريغ ضغط المسؤوليات."),
        "ESFJ": MBTIProfile(code: "ESFJ", title: "المتعاون الاجتماعي", workRhythm: "ينجز بفعالية في أجواء منسجمة يسودها التعاون والوضوح.", communicationTip: "الاستماع الدافئ والاهتمام بالتفاصيل المشتركة يبني الثقة.", stressReset: "الهدوء المسائي وتدوين ثلاثة أمور ممتن لها."),
        "ISTP": MBTIProfile(code: "ISTP", title: "العملي المرن", workRhythm: "يفضل العمل المباشر وحل المشكلات الواقعية بأقل كلام.", communicationTip: "حافظ على الحوار عملياً ومباشراً دون قيود زائدة.", stressReset: "نشاط حركي أو تغيير المكان لإعادة شحن التركيز."),
        "ISFP": MBTIProfile(code: "ISFP", title: "الفنان الهادئ", workRhythm: "يعمل بانسجام تام في أجواء جمالية ومرنة بلا ضغط مصطنع.", communicationTip: "الصدق البسيط والمساحة الشخصية أساس أي حوار مريح معه.", stressReset: "الاستماع لأصوات الطبيعة أو التمشي في الهواء الطلق."),
        "ESTP": MBTIProfile(code: "ESTP", title: "المبادر العملي", workRhythm: "يتحرك بسرعة في المواقف المتغيرة ويتعلم بالتجربة الفعلية.", communicationTip: "قدّم له الخلاصة القابلة للتنفيذ فوراً.", stressReset: "تحويل الطاقة إلى تمرين بدني ثم جلسة تركيز قصيرة."),
        "ESFP": MBTIProfile(code: "ESFP", title: "الحيوي المتفاعل", workRhythm: "ينشر الحيوية في الفريق ويتألق في المهام التفاعلية المباشرة.", communicationTip: "الأجواء الإيجابية والوضوح المرح يحفزان تعاونه.", stressReset: "موازنة النشاط الاجتماعي بوقت هادئ لإغلاق اليوم.")
    ]

    static func communicationBridge(first: String, second: String) -> String {
        let fE = first.hasPrefix("E")
        let sE = second.hasPrefix("E")
        let fT = first.dropFirst(2).hasPrefix("T")
        let sT = second.dropFirst(2).hasPrefix("T")

        var points: [String] = []
        if fE != sE {
            points.append("• إيقاع الطاقة: يفضّل أحدكما الحوار الفوري والآخر يحتاج بضع دقائق للتأمل؛ اتفقا على إرسال نقاط الاجتماع مسبقاً.")
        } else {
            points.append("• إيقاع الطاقة: تتشاركان أسلوباً متقارباً في التفاعل، مما يسهّل التفاهم في الحوارات اليومية.")
        }

        if fT != sT {
            points.append("• أسلوب اتخاذ القرار: يركز أحدكما على المعايير المنطقية بينما يركز الآخر على الأثر الإنساني؛ اجمعا بين الكفاءة ومراعاة المشاعر.")
        } else {
            points.append("• أسلوب اتخاذ القرار: تتشابهان في وزن القرارات، فاحرصا على سماع وجهة نظر مغايرة قبل القرارات الكبيرة.")
        }

        points.append("• قاعدة ذهبية: اختتما كل نقاش بخطوة واحدة واضحة وموعد متفق عليه.")
        return points.joined(separator: "\n")
    }
}

struct MBTIAssessmentView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PersonalityResult.createdAt, order: .reverse) private var savedResults: [PersonalityResult]

    @State private var answers: [Int: String] = [:]
    @State private var isQuizExpanded = false
    @State private var partnerCode = "ENFJ"

    private var palette: MadarPalette { themeManager.palette }

    var body: some View {
        VStack(spacing: 16) {
            if let latest = savedResults.first, !isQuizExpanded {
                let profile = MBTIData.profile(for: latest.typeCode)
                resultCard(profile: profile)
                communicationCard(userCode: profile.code)
            } else {
                quizCard
            }
        }
    }

    private func resultCard(profile: MBTIProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("نمط شخصيتك")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    Text("\(profile.code) — \(profile.title)")
                        .font(.title3.bold())
                        .foregroundStyle(palette.accentGold)
                }
                Spacer()
                Button("إعادة الاختبار") {
                    answers.removeAll()
                    isQuizExpanded = true
                }
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(palette.surfaceElevated))
                .foregroundStyle(palette.textPrimary)
            }

            Divider().overlay(palette.border)

            infoRow(title: "إيقاع العمل والتركيز", body: profile.workRhythm)
            infoRow(title: "مفتاح التواصل الفعّال", body: profile.communicationTip)
            infoRow(title: "استعادة التوازن", body: profile.stressReset)
        }
        .madarCard(palette)
    }

    private func infoRow(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(palette.accentGold)
            Text(body)
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)
        }
    }

    private func communicationCard(userCode: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("دليل التوافق والتواصل العملي", systemImage: "person.2.wave.2.fill")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            Text("اختر نمط زميلك أو شريكك للحصول على نصائح عملية لتحسين التفاهم في العمل والعلاقات:")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            Picker("نمط الطرف الآخر", selection: $partnerCode) {
                ForEach(MBTIData.allCodes, id: \.self) { code in
                    Text(code).tag(code)
                }
            }
            .pickerStyle(.menu)
            .tint(palette.accentGold)

            Text(MBTIData.communicationBridge(first: userCode, second: partnerCode))
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)
                .lineSpacing(5)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
        }
        .madarCard(palette)
    }

    private var quizCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("تحليل الشخصية العلمي وأسلوب العمل (12 سؤالاً)")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            Text("اختبار عملي مبني على تفضيلات التركيز واتخاذ القرار لتحسين إنتاجيتك وتواصلك.")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            ForEach(MBTIData.questions) { q in
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(q.id). \(q.text)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.textPrimary)

                    choiceButton(question: q, label: q.optionA, trait: q.traitA)
                    choiceButton(question: q, label: q.optionB, trait: q.traitB)
                }
                .madarCard(palette)
            }

            Button {
                let code = computeTypeCode()
                let profile = MBTIData.profile(for: code)
                modelContext.insert(PersonalityResult(typeCode: profile.code, summaryTitle: profile.title))
                isQuizExpanded = false
                CoreHapticsEngine.shared.playSuccessTap()
            } label: {
                Text("عرض تحليل شخصيتي الآن")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 14).fill(palette.accentGold))
                    .foregroundStyle(palette.onAccent)
            }
            .disabled(answers.count < MBTIData.questions.count)
            .opacity(answers.count < MBTIData.questions.count ? 0.5 : 1.0)
        }
    }

    private func choiceButton(question: MBTIData.Question, label: String, trait: String) -> some View {
        let selected = answers[question.id] == trait
        return Button {
            answers[question.id] = trait
            CoreHapticsEngine.shared.playLightTap()
        } label: {
            HStack {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selected ? palette.onAccent : palette.accentGold)
                Text(label)
                    .font(.caption)
                    .multilineTextAlignment(.leading)
                Spacer()
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 10).fill(selected ? palette.accentGold : palette.surfaceElevated))
            .foregroundStyle(selected ? palette.onAccent : palette.textPrimary)
        }
        .buttonStyle(.plain)
    }

    private func computeTypeCode() -> String {
        let traits = answers.values
        let e = traits.filter { $0 == "E" }.count >= traits.filter { $0 == "I" }.count ? "E" : "I"
        let s = traits.filter { $0 == "S" }.count >= traits.filter { $0 == "N" }.count ? "S" : "N"
        let t = traits.filter { $0 == "T" }.count >= traits.filter { $0 == "F" }.count ? "T" : "F"
        let j = traits.filter { $0 == "J" }.count >= traits.filter { $0 == "P" }.count ? "J" : "P"
        return "\(e)\(s)\(t)\(j)"
    }
}
