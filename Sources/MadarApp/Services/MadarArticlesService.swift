import Foundation

enum MadarArticleCategory: String, CaseIterable, Identifiable, Codable {
    case all = "الكل"
    case sleepFocus = "النوم والتركيز"
    case skySpace = "السماء والفضاء"
    case constellationsCulture = "الكوكبات وتطوير الذات"
    case saved = "المحفوظات"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .sleepFocus: return "moon.zzz.fill"
        case .skySpace: return "safari.fill"
        case .constellationsCulture: return "book.pages.fill"
        case .saved: return "bookmark.fill"
        }
    }
}

struct MadarArticle: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let category: String
    let publishedAt: String
    let readingMinutes: Int
    let iconName: String
    let paragraphs: [String]
    let takeaways: [String]
}

private struct MadarArticlesFeedEnvelope: Codable {
    let updatedAt: String
    let articles: [MadarArticle]
}

@Observable
@MainActor
final class MadarArticlesService {
    private static let feedURLString = "https://drahmedelgarhy.github.io/madar-ios/articles.json"
    private static let cacheKey = "madar.articles.cache.v1"

    var articles: [MadarArticle] = []
    var isRefreshing: Bool = false
    var lastUpdatedLabel: String = "محدّث الآن"

    init() {
        let baseEditorial = Self.loadCached() ?? Self.embeddedArticles
        let cachedDaily = Self.convertDailyArticles(from: DailyZodiacSharedStore.loadCachedEnvelope())
        self.articles = Self.mergeArticles(daily: cachedDaily, editorial: baseEditorial)
        Task { await refresh() }
    }

    func refresh() async {
        isRefreshing = true
        defer { isRefreshing = false }

        var editorial = Self.loadCached() ?? Self.embeddedArticles
        if let url = URL(string: Self.feedURLString) {
            do {
                var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
                req.setValue("application/json", forHTTPHeaderField: "Accept")
                let (data, response) = try await URLSession.shared.data(for: req)
                if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                   let envelope = try? JSONDecoder().decode(MadarArticlesFeedEnvelope.self, from: data),
                   !envelope.articles.isEmpty {
                    editorial = envelope.articles
                    self.lastUpdatedLabel = envelope.updatedAt
                    UserDefaults.standard.set(data, forKey: Self.cacheKey)
                }
            } catch {
                // Keep cached editorial articles gracefully
            }
        }

        let dailyFeed = await DailyZodiacSharedStore.fetchLatestFeed()
        let dailyArticles = Self.convertDailyArticles(from: dailyFeed)
        let merged = Self.mergeArticles(daily: dailyArticles, editorial: editorial)
        if !merged.isEmpty {
            self.articles = merged
        }
    }

    private static func convertDailyArticles(from envelope: MadarDailyFeedEnvelope?) -> [MadarArticle] {
        guard let day = DailyZodiacSharedStore.activeDay(from: envelope) else { return [] }
        return day.articles.map { dto in
            var paragraphs: [String] = []
            if !dto.quickAnswerAr.isEmpty {
                paragraphs.append(dto.quickAnswerAr)
            }
            for sec in dto.sections {
                if !sec.heading.isEmpty && !sec.body.isEmpty {
                    paragraphs.append("\(sec.heading): \(sec.body)")
                } else if !sec.body.isEmpty {
                    paragraphs.append(sec.body)
                }
            }
            let wordCount = paragraphs.joined(separator: " ").split(separator: " ").count
            let minutes = max(2, min(8, wordCount / 140))
            return MadarArticle(
                id: "daily-\(dto.slug)",
                title: dto.titleAr,
                subtitle: dto.quickAnswerAr,
                category: dto.categoryLabelAr.isEmpty ? "برجك اليومي وطاقة اليوم" : dto.categoryLabelAr,
                publishedAt: dto.dateArabic,
                readingMinutes: minutes,
                iconName: "sun.and.horizon.fill",
                paragraphs: paragraphs.isEmpty ? [dto.titleAr] : paragraphs,
                takeaways: dto.actionChecklist
            )
        }
    }

    private static func mergeArticles(daily: [MadarArticle], editorial: [MadarArticle]) -> [MadarArticle] {
        var seen = Set<String>()
        var combined: [MadarArticle] = []
        // Put fresh daily zodiac articles first alongside evergreen editorial articles
        for item in daily + editorial {
            if seen.insert(item.id).inserted {
                combined.append(item)
            }
        }
        return combined
    }

    private static func loadCached() -> [MadarArticle]? {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let envelope = try? JSONDecoder().decode(MadarArticlesFeedEnvelope.self, from: data) else {
            return nil
        }
        return envelope.articles
    }

    static let embeddedArticles: [MadarArticle] = [
        MadarArticle(
            id: "deep-sleep-soundscapes-science",
            title: "علم النوم العميق: كيف تهدّئ الأصوات الطبيعية والضوضاء الوردية جهازك العصبي؟",
            subtitle: "لماذا يساعد دمج المطر الهادئ مع الضوضاء البنية على حجب التشتت الصوتي وتسريع الاستغراق في النوم.",
            category: MadarArticleCategory.sleepFocus.rawValue,
            publishedAt: "26 ديسمبر 2026",
            readingMinutes: 4,
            iconName: "waveform.path.ecg",
            paragraphs: [
                "لا يستيقظ الدماغ أثناء النوم بسبب ارتفاع الصوت وحده، بل بسبب التغيّر المفاجئ في مستوى الضجيج المحيط مثل إغلاق باب أو حركة السيارات. وهنا تظهر فعالية «العزل الصوتي الناعم» عبر الأصوات المستمرة.",
                "تعمل الضوضاء الوردية والبنية وأصوات المطر وأمواج البحر على إنشاء بساط صوتي متوازن يقلل الفارق بين السكون والضجيج المفاجئ، مما يمنح القشرة السمعية إشارة أمان واستقرار طوال الليل.",
                "في ميكسر مدار الصوتي يمكنك دمج طبقة طبيعية دافئة مثل المطر أو الغابة الليلية مع همهمة منخفضة التردد مثل المروحة أو الضوضاء البنية، ثم ضبط مؤقت التلاشي التلقائي لمدة 30 أو 45 دقيقة لتغفو بسلاسة دون انقطاع."
            ],
            takeaways: [
                "اخفض مستوى الصوت ليكون خلفية لطيفة تساوي همساً هادئاً.",
                "استخدم مؤقت التلاشي التدريجي (30 دقيقة) بدلاً من التشغيل الصاخب.",
                "جرّب معاينة 5 ثوانٍ في مدار لاختيار التردد الأكثر راحة لأذنك."
            ]
        ),
        MadarArticle(
            id: "how-to-read-birth-sky-chart",
            title: "كيف تقرأ خريطة سماء يوم ميلادك؟ الدليل الفلكي المبسط للكوكبات الـ 12",
            subtitle: "فهم علمي واضح لدائرة البروج السماوية ومواقع الشمس والقمر والكواكب لحظة ولادتك.",
            category: MadarArticleCategory.skySpace.rawValue,
            publishedAt: "26 ديسمبر 2026",
            readingMinutes: 5,
            iconName: "safari.fill",
            paragraphs: [
                "عندما ننظر إلى السماء من كوكب الأرض، يبدو لنا أن الشمس تتحرك على مدار العام عبر شريط سماوي يُعرف بدائرة البروج (Ecliptic)، وينقسم هذا المسار إلى 12 قطاعاً فلكياً ترتبط بالكوكبات الشهيرة من الحمل إلى الحوت.",
                "تُظهر خريطة سماء يوم ميلادك في مدار مواقع سبعة أجرام رئيسية في تلك اللحظة: الشمس، القمر، عطارد، الزهرة، المريخ، المشتري، وزحل، إضافة إلى شكل القمر الحقيقي ونسبة إضاءته في الليلة التي وُلدت فيها.",
                "من أمتع التفاصيل الفلكية التي يمكنك استكشافها هو المقارنة بين «الكوكبة الشمسية» و«طور القمر بميلادك»؛ فمعرفة ما إذا كنت قد وُلدت في ليلة بدر مكتمل أم هلال متزايد تمنحك صلة بصرية حقيقية بالسماء."
            ],
            takeaways: [
                "افتح تبويب «السماء ← خريطة الميلاد» وأدخل تاريخ ميلادك لرسم الخريطة 360°.",
                "تعرّف على ألمع نجم في كوكبتك الشمسية وموسم رصده في السماء الليلية.",
                "يمكنك حفظ بطاقة خريطة سمائك كصورة عالية الدقة ومشاركتها."
            ]
        ),
        MadarArticle(
            id: "breathing-478-neuroscience",
            title: "تقنية التنفس 4-7-8: كيف تُعيد ضبط إيقاعك الذهني خلال دقيقة واحدة؟",
            subtitle: "آلية إطالة الزفير وتأثيرها المباشر على خفض التوتر وتحسين جودة التركيز اليومي.",
            category: MadarArticleCategory.sleepFocus.rawValue,
            publishedAt: "25 ديسمبر 2026",
            readingMinutes: 3,
            iconName: "wind",
            paragraphs: [
                "يرتبط إيقاع التنفس مباشرة بسرعة نبض القلب؛ فعند الشهيق يرتفع النبض قليلاً، وعند الزفير البطيء ينشط العصب الحائر المسؤول عن تهدئة الجسم واستعادة الوضوح الذهني.",
                "تعتمد قاعدة 4-7-8 على شهيق هادئ لأربع ثوانٍ، ثم ثبات لطيف لسبع ثوانٍ، يتبعه زفير بطيء ممتد لثماني ثوانٍ. تكرار 4 دورات فقط كافٍ لتقليل التشتت الذهني قبل الاجتماعات أو قبل النوم.",
                "استوديو التنفس في مدار يدمج اهتزازات CoreHaptics الدقيقة في الآيفون، ما يتيح لك إغماض عينيك واتباع الإيقاع باللمس فقط دون النظر إلى الشاشة."
            ],
            takeaways: [
                "اجعل الزفير أطول من الشهيق لتنشيط استجابة الهدوء الطبيعية.",
                "ابدأ بـ 3 إلى 4 دورات يومياً قبل بدء أول جلسة عمل عميق.",
                "استخدم الاهتزاز التفاعلي في استوديو التنفس أثناء إغلاق العينين."
            ]
        ),
        MadarArticle(
            id: "twelve-ecliptic-constellations-heritage",
            title: "الكوكبات المسارية الإثنا عشر: رحلة ثقافية وعلمية من الحمل إلى الحوت",
            subtitle: "كيف رصد الفلكيون العرب والقدماء شريط الكوكبات لتحديد الفصول والملاحة الليلية.",
            category: MadarArticleCategory.constellationsCulture.rawValue,
            publishedAt: "24 ديسمبر 2026",
            readingMinutes: 5,
            iconName: "book.pages.fill",
            paragraphs: [
                "منذ آلاف السنين، استخدم العلماء والملاحون الكوكبات الإثني عشر على طول مسار الشمس كساعة سماوية ضخمة لمعرفة مواسم الزراعة والسفر والاعتدالين الربيعي والخريفي.",
                "أسهم الفلكيون العرب كالصوفي والبتاني في توثيق مواقع هذه النجوم بدقة مذهلة، ولا تزال عشرات الأسماء العربية حاضرة في الفلك الحديث مثل الدبران في كوكبة الثور، وقلب العقرب، وسعد السعود في الدلو.",
                "في مدار نحتفي بهذا الإرث العلمي والثقافي عبر خرائط فلكية دقيقة وأكاديمية فضاء مصغّرة تساعدك على تمييز الكوكبات والكواكب بالعين المجردة في سماء مدينتك."
            ],
            takeaways: [
                "الدبران والثريا في كوكبة الثور من أسهل المعالم للرصد شتاءً.",
                "قلب العقرب وكوكبة القوس تشير مباشرة نحو مركز مجرة درب التبانة.",
                "استكشف دروس أكاديمية الفضاء في تبويب المزيد لتثبيت معلوماتك."
            ]
        ),
        MadarArticle(
            id: "moon-phases-stargazing-guide",
            title: "دليل أطوار القمر للرصد الليلي: متى تكون السماء في أفضل حالات الصفاء؟",
            subtitle: "فهم العلاقة بين نسبة إضاءة القمر ورؤية الكواكب وزخات الشهب بالعين المجردة.",
            category: MadarArticleCategory.skySpace.rawValue,
            publishedAt: "23 ديسمبر 2026",
            readingMinutes: 4,
            iconName: "moon.fill",
            paragraphs: [
                "يمر القمر بدورة كاملة تستغرق 29.5 يوماً تقريباً بين محاقين متتاليين، تتغير خلالها نسبة الإضاءة من 0% حتى البدر المكتمل 100% ثم تتناقص مجدداً.",
                "إذا كنت تخطط لرصد زخات الشهب أو النجوم الخافتة، فإن ليالي المحاق والهلال المبكر هي الأفضل على الإطلاق لأن سطوع القمر لا يحجب الضوء الضعيف للنجوم.",
                "أما إذا أردت رصد فوهات القمر وتفاصيله بتلسكوب صغير أو منظار، فإن طوري التربيع الأول والأخير يمنحان ظلالاً جانبية مذهلة تُبرز تضاريس السطح بوضوح يفوق ليلة البدر."
            ],
            takeaways: [
                "راقب طور القمر يومياً من ويدجت مدار على شاشة القفل.",
                "ليالي المحاق هي المثالية لرصد زخات الشهب والنجوم الخافتة.",
                "سجّل مشاهداتك الليلية وتقييم صفاء السماء داخل سجل الرصد في المفكرة."
            ]
        ),
        MadarArticle(
            id: "pomodoro-deep-work-rhythm",
            title: "فن التركيز العميق: كيف تبني يومك حول 3 أولويات فقط؟",
            subtitle: "تطبيق منهجية الأولويات الثلاث مع مؤقت Dynamic Island لتحقيق إنجاز حقيقي دون إنهاك.",
            category: MadarArticleCategory.sleepFocus.rawValue,
            publishedAt: "22 ديسمبر 2026",
            readingMinutes: 4,
            iconName: "timer",
            paragraphs: [
                "أكبر سبب للتشتت اليومي ليس قلة الوقت، بل تكديس قوائم طويلة تضم 15 مهمة غير مرتبة. عندما تختار 3 أولويات واضحة صباحاً، تمنح ذهنك مساراً محدداً وتقلل إجهاد اتخاذ القرار.",
                "اقرن كل أولوية بجلسة تركيز محددة المدة (25 أو 45 دقيقة) مع إخفاء المشتتات؛ وبفضل ميزة الأنشطة الحية (Live Activities) في مدار، يظل العداد ظاهراً بهدوء على شاشة القفل وDynamic Island دون الحاجة لفتح الهاتف كل دقيقة.",
                "بعد إنهاء كل جلسة، امنح نفسك 5 دقائق راحة بعيداً عن الشاشات، ثم سجّل مستوى طاقتك في الرئيسية لتكتشف عبر الرسم البياني أفضل ساعات إنتاجيتك الأسبوعية."
            ],
            takeaways: [
                "حدّد 3 أولويات فقط عبر روتين الإطلاق الصباحي في 3 دقائق.",
                "فعّل مؤقت التركيز على Dynamic Island لمتابعة الوقت دون تشتت.",
                "راجع منحنى الطاقة الأسبوعي لمعرفة ساعات ذروة تركيزك."
            ]
        ),
        MadarArticle(
            id: "evening-journaling-clarity",
            title: "التدوين المسائي لخمس دقائق: كيف يحسّن صفاء ذهنك وجودة نومك؟",
            subtitle: "تفريغ الأفكار المعلقة قبل النوم بطريقة منظمة ومحمية بالكامل على جهازك.",
            category: MadarArticleCategory.constellationsCulture.rawValue,
            publishedAt: "21 ديسمبر 2026",
            readingMinutes: 3,
            iconName: "book.closed.fill",
            paragraphs: [
                "تشير دراسات علم النفس السلوكي إلى أن كتابة المهام والأفكار المعلقة قبل النوم بخمس دقائق فقط تقلّل الوقت اللازم للاستغراق في النوم لأنها تُخرج التفاصيل من دائرة القلق الذهني إلى الورق.",
                "في مفكرة مدار الآمنة، يمكنك الإجابة عن سؤال تأملي موجه يومياً كتابةً أو عبر الإملاء الصوتي بالعربية، مع حماية كاملة بـ Face ID وتخزين محلي خاص على جهازك فقط.",
                "ومع نهاية الشهر، تتيح لك ميزة التقرير الشهري PDF استعراض تطور مزاجك وعاداتك وتدويناتك في ملف مرتب يساعدك على قياس تقدمك بواقعية."
            ],
            takeaways: [
                "اكتب 3 أسطر فقط كل مساء: إنجاز اليوم، شعورك الحالي، وخطوة الغد.",
                "فعّل قفل Face ID من الإعدادات لحماية خصوصية مفكرتك.",
                "استخدم الإملاء الصوتي السريع عندما تكون متعباً من الكتابة."
            ]
        ),
        MadarArticle(
            id: "sky-events-2027-calendar",
            title: "خريطة أبرز الظواهر الفلكية لعام 2027: شهب، خسوف، واقترانات مدهشة",
            subtitle: "دليل المواعيد السماوية الأبرز التي يمكنك تفعيل تنبيهاتها داخل التقويم الفلكي في مدار.",
            category: MadarArticleCategory.skySpace.rawValue,
            publishedAt: "20 ديسمبر 2026",
            readingMinutes: 4,
            iconName: "calendar.badge.clock",
            paragraphs: [
                "يحمل عام 2027 مجموعة رائعة من الأحداث السماوية التي يمكن رصد أغلبها بالعين المجردة دون تلسكوب، بدءاً من زخة شهب الرباعيات في يناير واقتران القمر اللامع بكوكب المشتري.",
                "في فبراير يشهد العام خسوفاً قمرياً شبه ظلي هادئاً، بينما تُعد ليالي أغسطس (زخة البرشاويات) وديسمبر (زخة التوأميات) الذروة السنوية لعشاق تصوير السماء والشهب.",
                "يمكنك من قسم «التقويم وناسا» في مدار تفعيل زر «نبّهني» بجانب أي ظاهرة ليصلك إشعار محلي قبل موعدها وتستعد للرصد في أفضل توقيت."
            ],
            takeaways: [
                "فعّل تنبيهات الظواهر المهمة في التقويم الفلكي داخل تبويب السماء.",
                "ابتعد قدر الإمكان عن إضاءة المدينة لرؤية الشهب بوضوح مضاعف.",
                "تابع صورة الفضاء اليومية من NASA لاكتشاف أسرار الكون يومياً."
            ]
        ),
        MadarArticle(
            id: "personality-communication-harmony",
            title: "فهم أنماط الشخصية الـ 16: مفتاح التواصل الهادئ في العمل والعلاقات",
            subtitle: "كيف تحوّل الفروق في أساليب التفكير واتخاذ القرار إلى نقطة قوة وتفاهم عملي.",
            category: MadarArticleCategory.constellationsCulture.rawValue,
            publishedAt: "19 ديسمبر 2026",
            readingMinutes: 4,
            iconName: "person.2.wave.2.fill",
            paragraphs: [
                "كثير من الخلافات اليومية في العمل أو الأسرة لا تعود لسوء نية، بل لاختلاف إيقاع استيعاب المعلومات واتخاذ القرار: فهناك من يستمد طاقته من الحوار المباشر، وهناك من يحتاج دقائق صمت لترتيب أفكاره.",
                "من خلال اختبار تحليل الشخصية العملي المكوّن من 12 سؤالاً في مدار، تكتشف نمطك السلوكي وإيقاع عملك المفضل، ثم تستخدم «دليل التوافق والتواصل العملي» لمعرفة أنسب طريقة للتفاهم مع أي نمط آخر.",
                "ومع أداة «بوصلة القرار الموضوعية»، يمكنك وزن أي خيار مهني أو شخصي عبر 4 معايير واضحة بعيداً عن التردد أو الاندفاع."
            ],
            takeaways: [
                "جرّب اختبار الشخصية العملي في تبويب «المزيد ← الشخصية والأكاديمية».",
                "استخدم دليل التواصل لاكتشاف نقاط الانسجام مع زملائك أو شريكك.",
                "اعتمد بوصلة القرار قبل الخطوات المهنية الكبيرة."
            ]
        )
    ]
}
