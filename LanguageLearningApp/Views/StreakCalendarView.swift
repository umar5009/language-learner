import SwiftUI

struct StreakCalendarView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var gameStore: GameStore

    var body: some View {
        StreakRewardView(
            streak: gameStore.streak,
            practiced: gameStore.practicedDays,
            showsClose: true,
            onKeepPracticing: { dismiss() }
        )
    }
}

struct StreakRewardView: View {
    let streak: Int
    let practiced: Set<String>
    var showsClose: Bool = true
    let onKeepPracticing: () -> Void

    @State private var flamePulse = false
    @State private var shownStreak = 0
    @State private var todayFilled = false
    @State private var weekFill = 0.0
    @State private var showHistory = false
    @State private var monthOffset = 0
    @State private var sparkle = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            StreakSparkles(active: sparkle)

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        flameHero
                        titleBlock
                        StreakWeekStrip(
                            practiced: practiced,
                            fillToday: todayFilled,
                            progress: weekFill,
                            onViewHistory: {
                                withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                                    showHistory.toggle()
                                }
                            }
                        )
                        if showHistory {
                            historyCard
                        }
                        championCard
                        Text("You're building an amazing habit.\nConsistency today, fluency tomorrow.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.78))
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                        keepPracticingButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            AnswerSoundPlayer.shared.playStreak()
            shownStreak = max(streak - (practiced.contains(GameStore.dayStamp()) ? 1 : 0), 0)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.12)) {
                shownStreak = streak
            }
            withAnimation(.easeInOut(duration: 0.75).repeatForever(autoreverses: true)) {
                flamePulse = true
            }
            sparkle = true
            weekFill = weekProgress(includingToday: false)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                    todayFilled = practiced.contains(GameStore.dayStamp())
                }
                withAnimation(.easeInOut(duration: 0.8)) {
                    weekFill = weekProgress(includingToday: true)
                }
            }
        }
    }

    private var header: some View {
        HStack {
            if showsClose {
                Button(action: onKeepPracticing) {
                    Image(systemName: "chevron.left")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)
            } else {
                Color.clear.frame(width: 36, height: 36)
            }
            Spacer()
            Text("Streak Reward")
                .font(.headline.bold())
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: "flame.fill")
                .font(.title2)
                .foregroundStyle(Color(red: 0.98, green: 0.62, blue: 0.16))
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var flameHero: some View {
        ZStack {
            Circle()
                .fill(Color.orange.opacity(0.22))
                .frame(width: 188, height: 188)
                .blur(radius: 18)
                .scaleEffect(flamePulse ? 1.08 : 0.94)
            Image(systemName: "flame.fill")
                .font(.system(size: 148, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 1.0, green: 0.55, blue: 0.12),
                            Color(red: 0.98, green: 0.72, blue: 0.16),
                            Color(red: 1.0, green: 0.86, blue: 0.32)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .scaleEffect(flamePulse ? 1.05 : 1)
                .shadow(color: Color.orange.opacity(0.55), radius: 18, y: 4)
            Text("\(shownStreak)")
                .font(.system(size: 68, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white, Color(red: 1.0, green: 0.93, blue: 0.62)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.55, green: 0.22, blue: 0.02).opacity(0.55), radius: 1, y: 2)
                .offset(y: 16)
                .contentTransition(.numericText())
        }
        .padding(.top, 8)
    }

    private var titleBlock: some View {
        VStack(spacing: 8) {
            Text("You're on a \(streak)-day streak!")
                .font(.title.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text("Keep it going!")
                .font(.title3.bold())
                .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
            HStack(spacing: 8) {
                Capsule()
                    .fill(Color(red: 0.98, green: 0.78, blue: 0.28).opacity(0.7))
                    .frame(width: 72, height: 1.5)
                Image(systemName: "sparkle")
                    .font(.caption.bold())
                    .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
                Capsule()
                    .fill(Color(red: 0.98, green: 0.78, blue: 0.28).opacity(0.7))
                    .frame(width: 72, height: 1.5)
            }
            Text("Practice every day to build your language skills and earn rewards.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)
        }
    }

    private var championCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Image(systemName: "laurel.leading")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
                    .offset(x: -18)
                Image(systemName: "laurel.trailing")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
                    .offset(x: 18)
                Image(systemName: "shield.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.86, blue: 0.38), Color(red: 0.92, green: 0.58, blue: 0.12)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Image(systemName: "flame.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 0.72, green: 0.28, blue: 0.04))
                    .offset(y: 1)
            }
            .frame(width: 68, height: 52)

            VStack(alignment: .leading, spacing: 4) {
                Text(streak >= 7 ? "Streak Champion" : "Streak Builder")
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
                Text("\(max(streak, 0)) days in a row!")
                    .font(.subheadline)
                    .foregroundStyle(.white)
                HStack(spacing: 6) {
                    Image(systemName: "sparkle")
                    Text("Milestones unlock bigger rewards.")
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .font(.caption)
                .foregroundStyle(.white.opacity(0.62))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.45))
        }
        .padding(16)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var historyCard: some View {
        VStack(spacing: 12) {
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

            HStack {
                ForEach(["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"], id: \.self) { day in
                    Text(day)
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                ForEach(Array(daysInMonth().enumerated()), id: \.offset) { _, day in
                    if let day {
                        let stamp = GameStore.dayStamp(for: day)
                        let practised = practiced.contains(stamp)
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
        }
        .padding(16)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var keepPracticingButton: some View {
        Button(action: onKeepPracticing) {
            HStack(spacing: 10) {
                Image(systemName: "crown.fill")
                    .font(.headline)
                Text("Keep Practicing")
                    .font(.headline.weight(.heavy))
            }
            .foregroundStyle(Color(red: 0.18, green: 0.12, blue: 0.04))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color(red: 1.0, green: 0.86, blue: 0.38), Color(red: 0.96, green: 0.68, blue: 0.16)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.top, 6)
    }

    private var monthDate: Date {
        Calendar.current.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private func daysInMonth() -> [Date?] {
        let calendar = Calendar.current
        let start = calendar.date(from: calendar.dateComponents([.year, .month], from: monthDate)) ?? monthDate
        let weekday = calendar.component(.weekday, from: start)
        let mondayBased = (weekday + 5) % 7
        let count = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        var days: [Date?] = Array(repeating: nil, count: mondayBased)
        for day in 0..<count {
            days.append(calendar.date(byAdding: .day, value: day, to: start))
        }
        return days
    }

    private func weekProgress(includingToday: Bool) -> Double {
        let stamps = StreakWeekStrip.weekStamps()
        let done = stamps.filter { stamp in
            if stamp == GameStore.dayStamp() { return includingToday && practiced.contains(stamp) }
            return practiced.contains(stamp)
        }.count
        return Double(done) / 7.0
    }
}
