import SwiftUI

struct RewardChestIcon: View {
    var open: Bool
    var glow: Bool = false

    var body: some View {
        ZStack {
            if glow {
                Circle()
                    .fill(GameTheme.gold.opacity(0.28))
                    .frame(width: 188, height: 188)
                    .blur(radius: 10)
            }
            Image(open ? "ChestOpen" : "ChestClosed")
                .resizable()
                .scaledToFit()
                .frame(width: 176, height: 176)
                .scaleEffect(open ? 1.08 : 1)
                .rotationEffect(.degrees(open ? -4 : 0))
        }
        .frame(width: 196, height: 188)
        .animation(.spring(response: 0.48, dampingFraction: 0.62), value: open)
    }
}

struct StreakFlameIcon: View {
    var size: CGFloat = 92
    var pulse: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.orange.opacity(0.2))
                .frame(width: size * 1.28, height: size * 1.28)
                .scaleEffect(pulse ? 1.1 : 0.94)
            Image("StreakFlame")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .scaleEffect(pulse ? 1.08 : 1)
                .rotationEffect(.degrees(pulse ? 4 : -3))
        }
    }
}

struct GemLifeChip: View {
    let imageName: String
    let count: Int
    var pulse: Bool = false
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 4 : 6) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: compact ? 18 : 22, height: compact ? 18 : 22)
                .scaleEffect(pulse ? 1.18 : 1)
            Text("\(count)")
                .font((compact ? Font.subheadline : Font.headline).bold().monospacedDigit())
                .foregroundStyle(compact ? Color.white : Color(red: 0.12, green: 0.22, blue: 0.18))
                .contentTransition(.numericText())
        }
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 5 : 6)
        .background(compact ? Color.white.opacity(0.12) : Color.white.opacity(0.88))
        .clipShape(Capsule())
        .accessibilityLabel("\(count) gem lives remaining")
    }
}

struct PathPrizeBadge: View {
    let prize: PathPrize
    let claimed: Bool
    let livesRemaining: Int
    let showLives: Bool
    var bob: Bool = false
    var compact: Bool = false

    var body: some View {
        VStack(spacing: compact ? 1 : 2) {
            ZStack {
                if !claimed {
                    Circle()
                        .fill(Color.white.opacity(0.28))
                        .frame(width: compact ? 24 : 46, height: compact ? 24 : 46)
                        .scaleEffect(bob ? 1.12 : 0.94)
                }
                Image(prize.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: gemSize, height: gemSize)
                    .opacity(claimed ? 0.55 : 1)
                    .offset(y: bob && !claimed ? -2 : 1)
                    .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
            }
            if claimed {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: compact ? 8 : 11, weight: .bold))
                    .foregroundStyle(Color(red: 0.18, green: 0.52, blue: 0.32))
            } else if showLives {
                Text("\(livesRemaining)")
                    .font(.system(size: compact ? 8 : 11, weight: .bold).monospacedDigit())
                    .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.18))
                    .padding(.horizontal, compact ? 4 : 6)
                    .padding(.vertical, 1)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Capsule())
            } else {
                Text("+\(prize.reward)")
                    .font(.system(size: compact ? 8 : 11, weight: .bold))
                    .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.18))
                    .padding(.horizontal, compact ? 4 : 6)
                    .padding(.vertical, 1)
                    .background(Color.white.opacity(0.86))
                    .clipShape(Capsule())
            }
        }
        .frame(width: compact ? 32 : 56)
    }

    private var gemSize: CGFloat {
        if compact { return claimed ? 16 : 20 }
        return claimed ? 28 : 38
    }
}

struct LifeHeartIcon: View {
    var filled: Bool
    var size: CGFloat = 18
    var pulse: Bool = false

    var body: some View {
        Image(filled ? "LifeHeart" : "LifeHeartEmpty")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .scaleEffect(pulse ? 1.28 : 1)
            .opacity(filled ? 1 : 0.72)
    }
}

struct LifeHeartRow: View {
    let remaining: Int
    var pulse: Bool = false
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<GameStore.maxHearts, id: \.self) { index in
                LifeHeartIcon(
                    filled: index < remaining,
                    size: size,
                    pulse: pulse && index == max(remaining - 1, 0)
                )
            }
        }
        .accessibilityLabel("\(remaining) lives remaining")
    }
}

struct AchievementBadgeIcon: View {
    let symbol: String
    let tint: Color
    var locked: Bool = false

    var body: some View {
        ZStack {
            if locked {
                Circle()
                    .fill(GameTheme.locked)
                    .frame(width: 64, height: 64)
                Image(systemName: "lock.fill")
                    .font(.title3.bold())
                    .foregroundStyle(GameTheme.muted)
            } else {
                Image("BadgeMedal")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 68, height: 68)
                    .shadow(color: tint.opacity(0.35), radius: 8)
            }
        }
        .frame(width: 68, height: 68)
    }
}

struct ConfettiBurst: View {
    @State private var animate = false
    private let colors: [Color] = [GameTheme.gold, GameTheme.path, GameTheme.gem, .orange, GameTheme.heart, .white]

    var body: some View {
        ZStack {
            ForEach(0..<22, id: \.self) { index in
                Capsule()
                    .fill(colors[index % colors.count])
                    .frame(width: index.isMultiple(of: 3) ? 7 : 5, height: 14)
                    .offset(
                        x: animate ? CGFloat((index % 11) - 5) * 22 : 0,
                        y: animate ? -90 - CGFloat(index % 6) * 18 : 8
                    )
                    .rotationEffect(.degrees(animate ? Double(index * 32) : 0))
                    .opacity(animate ? 0 : 1)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.15)) {
                animate = true
            }
        }
        .allowsHitTesting(false)
    }
}

struct CorrectAnswerBurst: View {
    @State private var pop = false

    var body: some View {
        ZStack {
            ConfettiBurst()
            Image("PathStar")
                .resizable()
                .scaledToFit()
                .frame(width: 78, height: 78)
                .scaleEffect(pop ? 1 : 0.2)
                .opacity(pop ? 1 : 0)
                .shadow(color: GameTheme.gold.opacity(0.5), radius: 16)
        }
        .onAppear {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.52)) {
                pop = true
            }
        }
        .allowsHitTesting(false)
    }
}
