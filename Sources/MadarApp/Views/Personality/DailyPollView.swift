import SwiftData
import SwiftUI

struct DailyPollView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PollVoteRecord.votedAt, order: .reverse) private var votes: [PollVoteRecord]

    private var palette: MadarPalette { themeManager.palette }
    private var todayKey: String { DailyPriority.dayKeyString(for: Date()) }
    private var poll: MadarSeedContent.DailyPollQuestion { MadarSeedContent.todayPoll() }

    private var todayVote: PollVoteRecord? {
        votes.first(where: { $0.dayKey == todayKey })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("تأمل اليوم التفاعلي", systemImage: "bubble.left.and.bubble.right.fill")
                .font(.headline)
                .foregroundStyle(palette.accentGold)

            Text(poll.title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(palette.textPrimary)

            ForEach(poll.options, id: \.self) { option in
                let isSelected = todayVote?.selectedOption == option
                Button {
                    saveVote(option)
                } label: {
                    HStack {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isSelected ? palette.onAccent : palette.accentGold)
                        Text(option)
                            .font(.subheadline)
                            .multilineTextAlignment(.leading)
                        Spacer()
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? palette.accentGold : palette.surfaceElevated)
                    )
                    .foregroundStyle(isSelected ? palette.onAccent : palette.textPrimary)
                }
                .buttonStyle(.plain)
            }

            if let todayVote {
                Text("تم تسجيل اختيارك اليوم: \(todayVote.selectedOption)")
                    .font(.caption)
                    .foregroundStyle(palette.successGreen)
            }

            if !votes.isEmpty {
                Divider().overlay(palette.border)
                Text("سجل اختياراتك السابقة (\(votes.count))")
                    .font(.caption.bold())
                    .foregroundStyle(palette.textSecondary)
                ForEach(votes.prefix(4)) { record in
                    HStack {
                        Text(record.dayKey)
                            .font(.caption2)
                            .foregroundStyle(palette.accentGold)
                        Text(record.selectedOption)
                            .font(.caption2)
                            .foregroundStyle(palette.textPrimary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .madarCard(palette)
    }

    private func saveVote(_ option: String) {
        if let existing = todayVote {
            existing.selectedOption = option
            existing.votedAt = Date()
        } else {
            modelContext.insert(PollVoteRecord(question: poll.title, selectedOption: option))
        }
        CoreHapticsEngine.shared.playSuccessTap()
    }
}
