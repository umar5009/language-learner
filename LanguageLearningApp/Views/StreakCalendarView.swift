import SwiftUI

struct StreakCalendarView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var gameStore: GameStore
    @State private var flamePulse = false
    @State private var monthOffset = 0
    @State private var todayFilled = false
    @State private var weekFill = 0.0
    @State private var shownStreak = 0

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.07, blue: 0.10),
                        Color(red: 0.16, green: 0.08, blue: 0.04),
                        Color(red: 0.05, green: 0.05, blue: 0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        StreakFlameIcon(size: 118, pulse: flamePulse)
                            .overlay {
                                Text("\(shownStreak)")
                                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                    .offset(y: 8)
                            }
                        Text("You're on a \(gameStore.streak)-day streak")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text(gameStore.practiced(on: GameStore.dayStamp()) ? "Today is filled in. Keep the flame going." : "Finish a stage today to fill this streak.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                            .multilineTextAlignment(.center)

                        StreakWeekStrip(
                            practiced: gameStore.practicedDays,
                            fillToday: todayFilled,
                            progress: weekFill
                        )

                        monthHeader
                        weekdayRow
                        dayGrid
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Streak Reward")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear {
                AnswerSoundPlayer.shared.playStreak()
                shownStreak = max(gameStore.streak - (gameStore.practiced(on: GameStore.dayStamp()) ? 1 : 0), 0)
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) {
                    shownStreak = gameStore.streak
                }
                withAnimation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true)) {
                    flamePulse = true
                }
                weekFill = weekProgress(includingToday: false)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                        todayFilled = gameStore.practiced(on: GameStore.dayStamp())
                    }
                    withAnimation(.easeInOut(duration: 0.8)) {
                        weekFill = weekProgress(includingToday: true)
                    }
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
                .foregroundStyle(.white)
            Spacer()
            Button { monthOffset -= 1 } label: {
                Image(systemName: "chevron.left")
            }
            Button { monthOffset += 1 } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(monthOffset >= 0)
        }
        .foregroundStyle(.white)
    }

    private var weekdayRow: some View {
        HStack {
            ForEach(["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"], id: \.self) { day in
                Text(day)
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.6))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var dayGrid: some View {
        let days = daysInMonth()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                if let day {
                    let stamp = GameStore.dayStamp(for: day)
                    let practised = gameStore.practiced(on: stamp)
                    Text("\(Calendar.current.component(.day, from: day))")
                        .font(.subheadline.bold())
                        .foregroundStyle(practised ? .black : .white.opacity(0.55))
                        .frame(width: 34, height: 34)
                        .background(practised ? Color.orange : Color.clear)
                        .clipShape(Circle())
                } else {
                    Color.clear.frame(width: 34, height: 34)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.06))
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

    private func weekProgress(includingToday: Bool) -> Double {
        let stamps = StreakWeekStrip.weekStamps()
        let done = stamps.filter { stamp in
            if stamp == GameStore.dayStamp() { return includingToday && gameStore.practiced(on: stamp) }
            return gameStore.practiced(on: stamp)
        }.count
        return Double(done) / 7.0
    }
}
