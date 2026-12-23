import SwiftUI

struct StageCelebrationView: View {
    let scoreText: String
    let xpText: String
    let streak: Int
    let streakIncreased: Bool
    let showChest: Bool
    var outOfHearts: Bool = false
    let onChestOpened: () -> Void
    let onFinished: () -> Void

    @State private var step: Step = .stage
    @State private var starScale = 0.4
    @State private var flamePulse = false
    @State private var chestOpen = false
    @State private var rewardLift = false
    @State private var shownStreak = 0
    @State private var heartDrop = false

    private enum Step {
        case stage, streak, chest, lives
    }

    var body: some View {
        ZStack {
            GameTheme.bg.ignoresSafeArea()
            if step == .stage && !outOfHearts {
                ConfettiBurst()
                    .offset(y: -40)
            }
            VStack(spacing: 22) {
                Spacer()
                switch step {
                case .stage:
                    stageBlock
                case .streak:
                    streakBlock
                case .chest:
                    chestBlock
                case .lives:
                    livesBlock
                }
                Spacer()
                GamePrimaryButton(title: buttonTitle) {
                    advance()
                }
            }
            .padding(24)
        }
        .onAppear {
            if outOfHearts {
                step = .lives
                AnswerSoundPlayer.shared.playHeartLoss()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) {
                    heartDrop = true
                }
            } else {
                AnswerSoundPlayer.shared.playStagePass()
                withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                    starScale = 1
                }
            }
        }
    }

    private var buttonTitle: String {
        if step == .chest && !chestOpen { return "OPEN CHEST" }
        return "CONTINUE"
    }

    private var stageBlock: some View {
        VStack(spacing: 16) {
            Image("PathStar")
                .resizable()
                .scaledToFit()
                .frame(width: 128, height: 128)
                .scaleEffect(starScale)
                .shadow(color: GameTheme.gold.opacity(0.45), radius: 18)
            Text("Stage passed")
                .font(.largeTitle.bold())
                .foregroundStyle(GameTheme.text)
            Text(scoreText)
                .font(.title3.bold())
                .foregroundStyle(GameTheme.gold)
            Text(xpText)
                .foregroundStyle(GameTheme.muted)
        }
    }

    private var streakBlock: some View {
        VStack(spacing: 16) {
            StreakFlameIcon(size: 118, pulse: flamePulse)
            Text("\(shownStreak)")
                .font(.system(size: 64, weight: .heavy, design: .rounded))
                .foregroundStyle(.orange)
                .contentTransition(.numericText())
            Text("day streak")
                .font(.title2.bold())
                .foregroundStyle(GameTheme.text)
            Text("You practised today. Keep the flame going.")
                .font(.subheadline)
                .foregroundStyle(GameTheme.muted)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            AnswerSoundPlayer.shared.playStreak()
            shownStreak = max(streak - 1, 0)
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7).delay(0.15)) {
                shownStreak = streak
            }
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                flamePulse = true
            }
        }
    }

    private var chestBlock: some View {
        VStack(spacing: 16) {
            RewardChestIcon(open: chestOpen, glow: true)
                .scaleEffect(chestOpen ? 1.04 : 1)
                .onTapGesture { openChest() }
            Text(chestOpen ? "Chest opened" : "A reward chest is waiting")
                .font(.title.bold())
                .foregroundStyle(GameTheme.text)
            if chestOpen {
                HStack(spacing: 8) {
                    Image(systemName: "diamond.fill")
                        .foregroundStyle(GameTheme.gem)
                    Text("+5 gems")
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
        .onAppear {
            AnswerSoundPlayer.shared.playGoal()
        }
    }

    private var livesBlock: some View {
        VStack(spacing: 16) {
            LifeHeartIcon(filled: false, size: 108, pulse: heartDrop)
            Text("Out of lives")
                .font(.largeTitle.bold())
                .foregroundStyle(GameTheme.text)
            Text("Practise to earn a life back, then try this stage again.")
                .font(.subheadline)
                .foregroundStyle(GameTheme.muted)
                .multilineTextAlignment(.center)
            LifeHeartRow(remaining: 0, size: 22)
        }
    }

    private func advance() {
        switch step {
        case .lives:
            onFinished()
        case .stage:
            if streakIncreased {
                step = .streak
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
        }
        AnswerSoundPlayer.shared.playChestOpen()
        onChestOpened()
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.12)) {
            rewardLift = true
        }
    }
}
