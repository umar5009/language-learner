import SwiftUI

struct StageCelebrationView: View {
    let scoreText: String
    let xpText: String
    var gemText: String? = nil
    var marksText: String? = nil
    var celebrationTitle: String = "Lesson Complete!"
    let streak: Int
    let streakIncreased: Bool
    let showChest: Bool
    var chestReward: Int = 5
    var playsCompanionVideo: Bool = false
    var outOfHearts: Bool = false
    let onChestOpened: () -> Void
    let onFinished: () -> Void

    @EnvironmentObject var gameStore: GameStore

    @State private var step: Step = .stage
    @State private var medalScale = 0.18
    @State private var medalSpin = -22.0
    @State private var titleIn = false
    @State private var xpShown = 0
    @State private var mascotIn = false
    @State private var flamePulse = false
    @State private var chestOpen = false
    @State private var chestOverlay = false
    @State private var rewardLift = false
    @State private var shownStreak = 0
    @State private var heartDrop = false
    @State private var todayFilled = false
    @State private var weekFill = 0.0
    @State private var sparkle = false

    private enum Step {
        case stage, streak, chest, lives
    }

    private var xpTarget: Int {
        Int(xpText.filter(\.isNumber)) ?? GameStore.lessonXP
    }

    var body: some View {
        ZStack {
            background
            if step == .stage && !outOfHearts {
                CelebrationConfetti()
            }
            if step == .streak {
                StreakRewardView(
                    streak: streak,
                    practiced: gameStore.practicedDays,
                    showsClose: false,
                    onKeepPracticing: advance
                )
            } else if step == .stage && !outOfHearts {
                stageScreen
            } else {
                VStack(spacing: 0) {
                    topBar
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            switch step {
                            case .stage:
                                EmptyView()
                            case .streak:
                                streakBlock
                            case .chest:
                                chestBlock
                            case .lives:
                                livesBlock
                            }
                        }
                        .frame(maxWidth: 520)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 22)
                        .padding(.top, 8)
                        .padding(.bottom, 28)
                    }
                    actionButtons
                        .frame(maxWidth: 520)
                        .padding(.horizontal, 22)
                        .padding(.bottom, 18)
                }
            }

            if chestOverlay {
                JewelBoxOpenOverlay(rewardText: "+\(chestReward) gems", autoDismiss: false, playsCompanionVideo: playsCompanionVideo) {
                    chestOverlay = false
                    onFinished()
                }
                .zIndex(2)
            }
        }
        .onAppear {
            if outOfHearts {
                step = .lives
                AnswerSoundPlayer.shared.playHeartLoss()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) {
                    heartDrop = true
                }
            } else {
                playStageIntro()
            }
        }
    }

    private var topBar: some View {
        HStack {
            if step == .stage && !outOfHearts {
                Button(action: onFinished) {
                    Image(systemName: "xmark")
                        .font(.headline.bold())
                        .foregroundStyle(Color(red: 0.12, green: 0.28, blue: 0.28))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.white.opacity(0.55)))
                }
                .buttonStyle(.plain)
            } else {
                Color.clear.frame(width: 36, height: 36)
            }
            Spacer()
            if step == .streak {
                HStack(spacing: 6) {
                    Image("StreakFlame")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18)
                    Text("\(streak)")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.white.opacity(0.08)))
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private var background: some View {
        Group {
            if step == .streak {
                LinearGradient(
                    colors: [
                        Color(red: 0.07, green: 0.06, blue: 0.09),
                        Color(red: 0.18, green: 0.08, blue: 0.03),
                        Color(red: 0.05, green: 0.05, blue: 0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else if step == .stage && !outOfHearts {
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.78, blue: 0.28),
                        Color(red: 0.55, green: 0.86, blue: 0.62),
                        Color(red: 0.10, green: 0.62, blue: 0.68)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else {
                GameTheme.bg
            }
        }
        .ignoresSafeArea()
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: advance) {
                HStack {
                    Text(buttonTitle)
                        .font(.headline.weight(.heavy))
                    Spacer()
                    Image(systemName: "arrow.right")
                        .font(.headline.bold())
                        .padding(8)
                        .background(Circle().fill(Color.white.opacity(0.22)))
                }
                .foregroundStyle(step == .stage ? Color(red: 0.12, green: 0.22, blue: 0.18) : .white)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(buttonFill)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
            }
            .buttonStyle(.plain)

            if step == .stage && !outOfHearts {
                ShareLink(item: shareText) {
                    Label("Share your progress", systemImage: "square.and.arrow.up")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private var buttonTitle: String {
        if step == .chest && !chestOpen { return "OPEN CHEST" }
        if step == .streak { return "KEEP PRACTICING" }
        return "CONTINUE"
    }

    private var buttonFill: some ShapeStyle {
        if step == .streak {
            return AnyShapeStyle(LinearGradient(colors: [Color.orange, Color(red: 0.95, green: 0.72, blue: 0.22)], startPoint: .leading, endPoint: .trailing))
        }
        if step == .stage {
            return AnyShapeStyle(LinearGradient(colors: [Color(red: 0.98, green: 0.82, blue: 0.28), Color(red: 0.28, green: 0.74, blue: 0.52)], startPoint: .leading, endPoint: .trailing))
        }
        return AnyShapeStyle(GameTheme.path)
    }

    private var shareText: String {
        "I finished a LinguaPath stage with \(scoreText) and a \(streak)-day streak."
    }

    private var stageScreen: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                Button(action: onFinished) {
                    Image(systemName: "xmark")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Color.white.opacity(0.28)))
                }
                .buttonStyle(.plain)
                Spacer()
                streakPill
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            Spacer(minLength: 8)

            HStack(spacing: 8) {
                titleBurst
                Text(celebrationTitle)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.08, green: 0.28, blue: 0.32))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                titleBurst
            }
            .opacity(titleIn ? 1 : 0)
            .offset(y: titleIn ? 0 : 14)

            sparkleRule
                .padding(.top, 8)
                .opacity(titleIn ? 1 : 0)

            Image("LessonMedal")
                .resizable()
                .scaledToFit()
                .frame(width: 210, height: 210)
                .scaleEffect(medalScale)
                .rotationEffect(.degrees(medalSpin))
                .shadow(color: Color.orange.opacity(0.35), radius: 16, y: 8)
                .padding(.top, 6)

            Text("+\(xpShown) XP")
                .font(.system(size: 52, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.18))
                .shadow(color: Color(red: 0.72, green: 0.42, blue: 0.05).opacity(0.35), radius: 0, y: 2)
                .contentTransition(.numericText())
                .padding(.top, 4)
                .opacity(titleIn ? 1 : 0)

            if let gemText {
                Text(gemText)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.08, green: 0.28, blue: 0.32))
                    .padding(.top, 2)
                    .opacity(titleIn ? 1 : 0)
            }

            if let marksText {
                Text(marksText)
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color(red: 0.08, green: 0.28, blue: 0.32))
                    .padding(.top, 4)
                    .opacity(titleIn ? 1 : 0)
            }

            sparkleRule
                .padding(.top, 2)
                .opacity(titleIn ? 1 : 0)

            Text("Great job!")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.top, 6)
                .opacity(titleIn ? 1 : 0)

            Image("OwlCelebrate")
                .resizable()
                .scaledToFit()
                .frame(height: 210)
                .scaleEffect(mascotIn ? 1 : 0.78)
                .offset(y: mascotIn ? 0 : 24)
                .opacity(mascotIn ? 1 : 0)
                .padding(.top, 0)

            Spacer(minLength: 6)

            Button(action: advance) {
                HStack {
                    Spacer()
                    Text("Continue")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                    Spacer()
                    Image(systemName: "arrow.right")
                        .font(.headline.bold())
                        .foregroundStyle(Color(red: 0.12, green: 0.55, blue: 0.52))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.white))
                }
                .foregroundStyle(.white)
                .padding(.leading, 22)
                .padding(.trailing, 10)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.99, green: 0.78, blue: 0.22),
                            Color(red: 0.45, green: 0.82, blue: 0.42),
                            Color(red: 0.18, green: 0.72, blue: 0.68)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: .black.opacity(0.16), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 22)

            ShareLink(item: shareText) {
                Label("Share your progress", systemImage: "square.and.arrow.up")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
            .padding(.top, 14)
            .padding(.bottom, 18)
        }
    }

    private var streakPill: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image("StreakFlame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                Text("\(max(streak, 0)) day streak!")
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(Color(red: 0.10, green: 0.32, blue: 0.34))
            }
            HStack(spacing: 3) {
                ForEach(0..<7, id: \.self) { index in
                    Image(systemName: "flame.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(index < min(max(streak, 0), 7) ? Color(red: 0.98, green: 0.48, blue: 0.12) : Color(red: 0.55, green: 0.64, blue: 0.66))
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            Capsule().fill(Color.white.opacity(0.72))
        )
    }

    private var titleBurst: some View {
        Image(systemName: "sparkle")
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.18))
    }

    private var sparkleRule: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkle")
                .font(.system(size: 11, weight: .bold))
            Capsule()
                .fill(Color(red: 0.98, green: 0.80, blue: 0.22))
                .frame(width: 156, height: 2.5)
            Image(systemName: "sparkle")
                .font(.system(size: 11, weight: .bold))
        }
        .foregroundStyle(Color(red: 0.98, green: 0.80, blue: 0.22))
    }

    private var streakBlock: some View {
        VStack(spacing: 12) {
            StreakFlameIcon(size: 104, pulse: flamePulse)

            Text("\(shownStreak)")
                .font(.system(size: 48, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [Color(red: 1.0, green: 0.86, blue: 0.32), Color.orange], startPoint: .top, endPoint: .bottom)
                )
                .contentTransition(.numericText())

            Text("You're on a \(streak)-day streak")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text("Keep it going")
                .font(.title3.bold())
                .foregroundStyle(Color.orange)
            Text("Today's practice filled your streak. Come back tomorrow to keep the flame lit.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))
                .multilineTextAlignment(.center)

            StreakWeekStrip(
                practiced: gameStore.practicedDays,
                fillToday: todayFilled,
                progress: weekFill
            )

            if streak >= 3 {
                HStack(spacing: 12) {
                    Image("StreakFlame")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 42, height: 42)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(streak >= 7 ? "Streak champion" : "Streak builder")
                            .font(.headline)
                            .foregroundStyle(Color.orange)
                        Text("\(streak) days in a row")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Spacer()
                    Image(systemName: "sparkles")
                        .foregroundStyle(Color.orange)
                }
                .padding()
                .background(Color.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .onAppear {
            AnswerSoundPlayer.shared.playStreak()
            shownStreak = max(streak - 1, 0)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.68).delay(0.12)) {
                shownStreak = streak
            }
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                flamePulse = true
            }
            sparkle = true
            weekFill = weekProgress(includingToday: false)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                    todayFilled = true
                }
                withAnimation(.easeInOut(duration: 0.85)) {
                    weekFill = weekProgress(includingToday: true)
                }
            }
        }
    }

    private var chestBlock: some View {
        VStack(spacing: 16) {
            RewardChestIcon(open: chestOpen, glow: true)
                .onTapGesture { openChest() }
            Text(chestOpen ? "Chest opened" : "A reward chest is waiting")
                .font(.title.bold())
                .foregroundStyle(GameTheme.text)
            if chestOpen {
                HStack(spacing: 8) {
                    Image("GemIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                    Text("+\(chestReward) gems")
                        .font(.title2.bold())
                        .foregroundStyle(GameTheme.gem)
                }
                .offset(y: rewardLift ? -8 : 18)
                .opacity(rewardLift ? 1 : 0)
            } else {
                Text("Tap the chest or Open Chest")
                    .font(.subheadline)
                    .foregroundStyle(GameTheme.muted)
            }
        }
        .padding(.top, 40)
    }

    private var livesBlock: some View {
        VStack(spacing: 16) {
            Image("GemIcon")
                .resizable()
                .scaledToFit()
                .frame(width: 108, height: 108)
                .scaleEffect(heartDrop ? 1 : 0.7)
                .opacity(heartDrop ? 1 : 0.4)
            Text("Out of gem lives")
                .font(.largeTitle.bold())
                .foregroundStyle(GameTheme.text)
            Text("A correct word uses 2 gems. A wrong word uses 3 gems. Practise to earn gem lives back, then try this stage again.")
                .font(.subheadline)
                .foregroundStyle(GameTheme.muted)
                .multilineTextAlignment(.center)
            GemLifeChip(count: 0, compact: true)
        }
        .padding(.top, 48)
    }

    private func playStageIntro() {
        AnswerSoundPlayer.shared.playStagePass()
        withAnimation(.spring(response: 0.55, dampingFraction: 0.58)) {
            medalScale = 1
            medalSpin = 0
        }
        withAnimation(.easeOut(duration: 0.45).delay(0.12)) {
            titleIn = true
        }
        withAnimation(.spring(response: 0.62, dampingFraction: 0.7).delay(0.28)) {
            mascotIn = true
        }
        xpShown = 0
        let target = xpTarget
        for value in 1...max(target, 1) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18 + Double(value) * 0.035) {
                withAnimation(.easeOut(duration: 0.08)) {
                    xpShown = min(value, target)
                }
            }
        }
    }

    private func weekProgress(includingToday: Bool) -> Double {
        let stamps = StreakWeekStrip.weekStamps()
        let done = stamps.filter { stamp in
            if stamp == GameStore.dayStamp() { return includingToday && gameStore.practiced(on: stamp) }
            return gameStore.practiced(on: stamp)
        }.count
        return Double(done) / 7.0
    }

    private func advance() {
        switch step {
        case .lives:
            onFinished()
        case .stage:
            if streakIncreased {
                step = .streak
                todayFilled = false
                weekFill = weekProgress(includingToday: false)
            } else if showChest {
                step = .chest
            } else {
                onFinished()
            }
        case .streak:
            if showChest {
                step = .chest
            } else {
                onFinished()
            }
        case .chest:
            if chestOpen {
                onFinished()
            } else {
                openChest()
            }
        }
    }

    private func openChest() {
        guard !chestOpen else { return }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.62)) {
            chestOpen = true
            chestOverlay = true
        }
        onChestOpened()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.12)) {
            rewardLift = true
        }
    }
}

struct StreakWeekStrip: View {
    let practiced: Set<String>
    var fillToday: Bool
    var progress: Double
    var onViewHistory: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your Streak")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    onViewHistory?()
                } label: {
                    HStack(spacing: 4) {
                        Text("View History")
                        Image(systemName: "chevron.right")
                    }
                    .font(.caption.bold())
                    .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
                }
                .buttonStyle(.plain)
                .disabled(onViewHistory == nil)
            }
            HStack(spacing: 0) {
                ForEach(Array(Self.weekDays().enumerated()), id: \.offset) { _, day in
                    let stamp = GameStore.dayStamp(for: day)
                    let isToday = stamp == GameStore.dayStamp()
                    let filled = practiced.contains(stamp) && (!isToday || fillToday)
                    VStack(spacing: 8) {
                        Text(Self.weekdayLabel(day))
                            .font(.caption2.bold())
                            .foregroundStyle(isToday ? Color(red: 0.98, green: 0.78, blue: 0.28) : .white.opacity(0.7))
                        ZStack {
                            Circle()
                                .stroke(isToday ? Color(red: 0.98, green: 0.78, blue: 0.28) : Color.white.opacity(0.18), lineWidth: 2)
                                .frame(width: 34, height: 34)
                            if filled && !isToday {
                                Circle()
                                    .fill(Color.orange)
                                    .frame(width: 34, height: 34)
                                Image(systemName: "checkmark")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .transition(.scale.combined(with: .opacity))
                            } else if filled && isToday {
                                Image("StreakFlame")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 18, height: 18)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .scaleEffect(filled && isToday ? 1.12 : 1)
                        .animation(.spring(response: 0.45, dampingFraction: 0.58), value: filled)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.12))
                    Capsule()
                        .fill(
                            LinearGradient(colors: [Color.orange, Color(red: 0.98, green: 0.78, blue: 0.28)], startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(width: max(10, geo.size.width * min(max(progress, 0), 1)))
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    static func weekDays() -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let mondayOffset = (weekday + 5) % 7
        let monday = calendar.date(byAdding: .day, value: -mondayOffset, to: today) ?? today
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: monday) }
    }

    static func weekStamps() -> [String] {
        weekDays().map { GameStore.dayStamp(for: $0) }
    }

    private static func weekdayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}

struct CelebrationConfetti: View {
    @State private var animate = false
    private let colors: [Color] = [
        Color(red: 0.98, green: 0.42, blue: 0.55),
        Color(red: 0.42, green: 0.78, blue: 0.98),
        Color(red: 0.98, green: 0.82, blue: 0.22),
        Color(red: 0.52, green: 0.86, blue: 0.42),
        Color(red: 0.72, green: 0.48, blue: 0.96),
        .white
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<32, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colors[index % colors.count])
                        .frame(width: index.isMultiple(of: 3) ? 8 : 6, height: 14)
                        .rotationEffect(.degrees(animate ? Double(index * 28) : 0))
                        .position(
                            x: CGFloat((index * 47) % Int(max(geo.size.width, 1))),
                            y: animate ? geo.size.height + 40 : -40 - CGFloat(index % 11) * 36
                        )
                        .opacity(0.92)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 2.6).repeatForever(autoreverses: false)) {
                    animate = true
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct StreakSparkles: View {
    var active: Bool
    @State private var twinkle = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<16, id: \.self) { index in
                    Image(systemName: "sparkle")
                        .font(.system(size: CGFloat(8 + index % 5)))
                        .foregroundStyle(Color.orange.opacity(twinkle ? 0.9 : 0.25))
                        .position(
                            x: CGFloat((index * 73) % Int(max(geo.size.width, 1))),
                            y: 80 + CGFloat((index * 41) % 220)
                        )
                        .scaleEffect(twinkle ? 1.15 : 0.7)
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    twinkle = true
                }
            }
        }
        .allowsHitTesting(false)
    }
}
