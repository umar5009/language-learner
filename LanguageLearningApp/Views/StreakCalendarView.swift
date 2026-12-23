import SwiftUI

struct StreakCalendarView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var gameStore: GameStore
    @State private var flamePulse = false
    @State private var monthOffset = 0

    var body: some View {
        NavigationStack {
            ZStack {
                GameTheme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        StreakFlameIcon(size: 112, pulse: flamePulse)
                        Text("\(gameStore.streak)")
                            .font(.system(size: 56, weight: .heavy, design: .rounded))
                            .foregroundStyle(.orange)
                        Text("day streak")
                            .font(.title3.bold())
                            .foregroundStyle(GameTheme.text)

                        monthHeader
                        weekdayRow
                        dayGrid
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Streak")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear {
                AnswerSoundPlayer.shared.playStreak()
                withAnimation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true)) {
                    flamePulse = true
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var monthDate: Date {
        Calendar.current.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private var monthHeader: some View {
        HStack {
            Text(monthDate.formatted(.dateTime.month(.wide).year()))
                .font(.headline)
                .foregroundStyle(GameTheme.text)
            Spacer()
            Button { monthOffset -= 1 } label: {
                Image(systemName: "chevron.left")
            }
            Button { monthOffset += 1 } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(monthOffset >= 0)
        }
        .foregroundStyle(GameTheme.text)
    }

    private var weekdayRow: some View {
        HStack {
            ForEach(["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"], id: \.self) { day in
                Text(day)
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.muted)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var dayGrid: some View {
        let days = daysInMonth()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                if let day {
                    let stamp = stamp(for: day)
                    let practised = gameStore.practiced(on: stamp)
                    Text("\(Calendar.current.component(.day, from: day))")
                        .font(.subheadline.bold())
                        .foregroundStyle(practised ? .black : GameTheme.muted)
                        .frame(width: 34, height: 34)
                        .background(practised ? Color.orange : Color.clear)
                        .clipShape(Circle())
                } else {
                    Color.clear.frame(width: 34, height: 34)
                }
            }
        }
        .padding()
        .background(GameTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func daysInMonth() -> [Date?] {
        let calendar = Calendar.current
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: monthDate)) ?? monthDate
        let weekday = calendar.component(.weekday, from: start)
        let pad = weekday - 1
        let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        var days: [Date?] = Array(repeating: nil, count: pad)
        for day in 0..<count {
            days.append(calendar.date(byAdding: .day, value: day, to: start))
        }
        return days
    }

    private func stamp(for date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 0, comps.month ?? 0, comps.day ?? 0)
    }
}
