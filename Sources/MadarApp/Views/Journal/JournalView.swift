import SwiftData
import SwiftUI

struct JournalView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(BiometricLockManager.self) private var lockManager
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \JournalEntry.createdAt, order: .reverse) private var entries: [JournalEntry]
    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @Query(sort: \HabitItem.sortOrder, order: .forward) private var habits: [HabitItem]
    @Query(sort: \PersonalityResult.createdAt, order: .reverse) private var personalityResults: [PersonalityResult]
    @Query(sort: \SkyObservationEntry.createdAt, order: .reverse) private var observations: [SkyObservationEntry]

    @State private var dictationManager = SpeechDictationManager()
    @State private var selectedPromptIndex = 0
    @State private var showSkyLog = false
    @State private var obsTarget = "القمر والمشتري"
    @State private var obsNotes = ""
    @State private var obsClarity: Double = 4
    @State private var draftBody = ""
    @State private var searchText = ""
    @State private var pdfReportURL: URL?
    @State private var showPaywall = false

    private var palette: MadarPalette { themeManager.palette }

    private var filteredEntries: [JournalEntry] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return entries }
        return entries.filter { $0.bodyText.localizedCaseInsensitiveContains(q) || $0.prompt.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                palette.backgroundGradient.ignoresSafeArea()

                if lockManager.isLockEnabled && !lockManager.isUnlocked {
                    lockedView
                } else {
                    unlockedContent
                }
            }
            .navigationTitle("المفكرة الآمنة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if lockManager.isLockEnabled && lockManager.isUnlocked {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            lockManager.lockIfNeeded()
                        } label: {
                            Image(systemName: "lock.fill")
                        }
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                MadarProPaywallView()
            }
        }
    }

    private var lockedView: some View {
        VStack(spacing: 18) {
            Image(systemName: "faceid")
                .font(.system(size: 56))
                .foregroundStyle(palette.accentGold)
            Text("المفكرة محمية بـ \(lockManager.biometricName)")
                .font(.title3.bold())
                .foregroundStyle(palette.textPrimary)
            Text("جميع تدويناتك محفوظة محلياً على جهازك فقط.")
                .font(.subheadline)
                .foregroundStyle(palette.textSecondary)

            Button {
                Task { await lockManager.unlock() }
            } label: {
                Label("فتح المفكرة", systemImage: "lock.open.fill")
                    .font(.headline)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(palette.accentGold))
                    .foregroundStyle(palette.onAccent)
            }

            if let err = lockManager.authErrorMessage {
                Text(err)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(24)
        .onAppear {
            Task { await lockManager.unlock() }
        }
    }

    private var unlockedContent: some View {
        VStack(spacing: 12) {
            Picker("الوضع", selection: $showSkyLog) {
                Text("المفكرة اليومية").tag(false)
                Text("سجل الرصد الليلي").tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: 16) {
                    if showSkyLog {
                        skyObservationLogSection
                    } else {
                        composerCard
                        reportCard
                        historySection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }

    private var skyObservationLogSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Label("تسجيل مشاهدة فلكية جديدة", systemImage: "binoculars.fill")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                TextField("الجرم أو الظاهرة (مثلاً: بدر ديسمبر، المشتري، شهب)", text: $obsTarget)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("صفاء السماء: \(Int(obsClarity)) / 5")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    Slider(value: $obsClarity, in: 1...5, step: 1)
                        .tint(palette.accentGold)
                }
                TextField("ملاحظات الرصد...", text: $obsNotes)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
                    .foregroundStyle(palette.textPrimary)
                Button("حفظ في سجل الرصد") {
                    let clean = obsTarget.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !clean.isEmpty else { return }
                    modelContext.insert(SkyObservationEntry(targetName: clean, skyClarityRating: Int(obsClarity), notes: obsNotes))
                    obsNotes = ""
                    CoreHapticsEngine.shared.playSuccessTap()
                }
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.accentGold))
                .foregroundStyle(palette.onAccent)
            }
            .madarCard(palette)

            if observations.isEmpty {
                Text("لم تسجّل مشاهدات فلكية بعد. وثّق أول رصد لك للقمر أو الكواكب الليلة!")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
            } else {
                ForEach(observations) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.targetName)
                                .font(.subheadline.bold())
                                .foregroundStyle(palette.accentGold)
                            Spacer()
                            Text("صفاء \(item.skyClarityRating)/5")
                                .font(.caption2.bold())
                                .foregroundStyle(palette.successGreen)
                        }
                        if !item.notes.isEmpty {
                            Text(item.notes)
                                .font(.caption)
                                .foregroundStyle(palette.textPrimary)
                        }
                        Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(palette.textSecondary)
                    }
                    .madarCard(palette)
                }
            }
        }
    }

    private var composerCard: some View {
        let prompt = MadarSeedContent.guidedJournalPrompts[selectedPromptIndex % MadarSeedContent.guidedJournalPrompts.count]
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("سؤال التأمل اليومي", systemImage: "square.and.pencil")
                    .font(.headline)
                    .foregroundStyle(palette.accentGold)
                Spacer()
                Button("تغيير السؤال") {
                    selectedPromptIndex = (selectedPromptIndex + 1) % MadarSeedContent.guidedJournalPrompts.count
                    CoreHapticsEngine.shared.playLightTap()
                }
                .font(.caption.bold())
                .foregroundStyle(palette.accentBlue)
            }

            Text(prompt)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.textPrimary)

            TextEditor(text: $draftBody)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 110)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                .foregroundStyle(palette.textPrimary)

            HStack(spacing: 10) {
                Button {
                    if dictationManager.canRecord(isPro: subscriptionManager.isPro) || dictationManager.isRecording {
                        dictationManager.toggleRecording(isPro: subscriptionManager.isPro) { spoken in
                            draftBody = spoken
                        }
                    } else {
                        showPaywall = true
                    }
                } label: {
                    Label(
                        dictationManager.isRecording ? "إيقاف الإملاء" : "إملاء صوتي عربي",
                        systemImage: dictationManager.isRecording ? "stop.circle.fill" : "mic.fill"
                    )
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(dictationManager.isRecording ? Color.red.opacity(0.85) : palette.surfaceElevated))
                    .foregroundStyle(dictationManager.isRecording ? Color.white : palette.accentGold)
                }

                Spacer()

                Button {
                    let clean = draftBody.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !clean.isEmpty else { return }
                    modelContext.insert(
                        JournalEntry(
                            prompt: prompt,
                            bodyText: clean,
                            isVoiceDictated: !dictationManager.transcribedText.isEmpty
                        )
                    )
                    draftBody = ""
                    dictationManager.transcribedText = ""
                    CoreHapticsEngine.shared.playSuccessTap()
                } label: {
                    Text("حفظ التدوينة")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(palette.accentGold))
                        .foregroundStyle(palette.onAccent)
                }
            }

            if !subscriptionManager.isPro {
                let left = dictationManager.remainingFreeUses(isPro: false)
                Text("الإملاء الصوتي المجاني المتبقي: \(left) من \(SpeechDictationManager.freeLimit)")
                    .font(.caption2)
                    .foregroundStyle(palette.textSecondary)
            }

            if let err = dictationManager.errorMessage {
                Text(err)
                    .font(.caption2)
                    .foregroundStyle(.red)
            }
        }
        .madarCard(palette)
    }

    private var reportCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("التقرير الشهري بصيغة PDF", systemImage: "doc.richtext.fill")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                if !subscriptionManager.isPro {
                    Label("Pro", systemImage: "lock.fill")
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(palette.accentGold))
                        .foregroundStyle(palette.onAccent)
                }
            }
            Text("احفظ ملخص مزاجك وعاداتك وأهم تدويناتك في ملف PDF منظم للمراجعة الشخصية.")
                .font(.caption)
                .foregroundStyle(palette.textSecondary)

            if let pdfReportURL {
                ShareLink(item: pdfReportURL) {
                    Label("مشاركة أو حفظ التقرير الآن", systemImage: "square.and.arrow.up")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.successGreen))
                        .foregroundStyle(palette.onAccent)
                }
            } else {
                Button {
                    if subscriptionManager.isPro {
                        pdfReportURL = MonthlyReportPDFGenerator.generatePDF(
                            moods: moods,
                            journalEntries: entries,
                            habits: habits,
                            personalityCode: personalityResults.first?.typeCode
                        )
                    } else {
                        showPaywall = true
                    }
                } label: {
                    Text(subscriptionManager.isPro ? "تصدير التقرير الشهري PDF" : "فتح ميزة تقارير PDF مع مدار برو")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                        .foregroundStyle(palette.accentGold)
                }
            }
        }
        .madarCard(palette)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("أرشيف المفكرة (\(entries.count))")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Spacer()
            }

            TextField("بحث في التدوينات...", text: $searchText)
                .textFieldStyle(.plain)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(palette.surface))
                .foregroundStyle(palette.textPrimary)

            if filteredEntries.isEmpty {
                Text("لا توجد تدوينات بعد. اكتب أول سطر لك اليوم أو استخدم الإملاء الصوتي.")
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .padding(.vertical, 12)
            } else {
                ForEach(filteredEntries) { entry in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(entry.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(palette.accentGold)
                            Spacer()
                            Button {
                                modelContext.delete(entry)
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundStyle(palette.textSecondary)
                            }
                        }
                        Text(entry.prompt)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(palette.textSecondary)
                        Text(entry.bodyText)
                            .font(.body)
                            .foregroundStyle(palette.textPrimary)
                    }
                    .madarCard(palette)
                }
            }
        }
    }
}
