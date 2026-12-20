import SwiftUI

struct LearnPathView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var activeNode: LessonNode?
    @State private var showHeartsAlert = false

    private var units: [LessonUnit] { LessonPathBuilder.units(for: course) }
    private var orderedIds: [String] { LessonPathBuilder.orderedNodeIds(for: course) }

    var body: some View {
        NavigationStack {
            ZStack {
                GameTheme.bg.ignoresSafeArea()
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 0) {
                            header
                            ForEach(units) { unit in
                                unitBanner(unit)
                                path(for: unit)
                            }
                            examFooter
                        }
                        .padding(.bottom, 88)
                    }
                    .onAppear {
                        if let current = gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds) {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                withAnimation { proxy.scrollTo(current, anchor: .center) }
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(item: $activeNode) { node in
                if let week = LessonPathBuilder.week(for: node, in: course) {
                    LessonSessionView(course: course, week: week, node: node)
                }
            }
            .alert(profile.text(.heartsEmpty), isPresented: $showHeartsAlert) {
                Button(profile.text(.refillHearts)) {
                    _ = gameStore.refillHeartsWithGems()
                }
                Button(profile.text(.done), role: .cancel) {}
            } message: {
                Text(profile.text(.heartsEmptyHint))
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(course.flagEmoji).font(.largeTitle)
                VStack(alignment: .leading, spacing: 2) {
                    Text(course.name)
                        .font(.title2.bold())
                        .foregroundStyle(GameTheme.text)
                    Text(profile.text(.gamePathSubtitle))
                        .font(.caption)
                        .foregroundStyle(GameTheme.muted)
                }
                Spacer()
                Image(currentLevelIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
            }
            HStack(spacing: 8) {
                GameStatChip(icon: "flame.fill", value: "\(gameStore.streak)", tint: .orange)
                GameStatChip(icon: "bolt.fill", value: "\(gameStore.xp)", tint: GameTheme.gold)
                GameStatChip(icon: "heart.fill", value: "\(gameStore.hearts)", tint: GameTheme.heart)
                GameStatChip(icon: "diamond.fill", value: "\(gameStore.gems)", tint: GameTheme.gem)
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private func unitBanner(_ unit: LessonUnit) -> some View {
        let unitScore = gameStore.unitScoreLabel(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        let unitGood = unit.nodes.allSatisfy { gameStore.hasGoodScore(courseId: course.id, nodeId: $0.id) }
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(profile.text(.unit).uppercased()) \(unit.index)  ·  \(unit.level)")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.85))
                Text(unit.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                if let unitScore {
                    Text(unitScore)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
            }
            Spacer()
            if unitGood {
                Image("PathStar")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
            } else {
                Image(levelIconName(for: unit.level))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
            }
        }
        .padding(16)
        .background(
            LinearGradient(colors: [GameTheme.path, GameTheme.pathDark], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 10)
    }

    private func path(for unit: LessonUnit) -> some View {
        VStack(spacing: 18) {
            ForEach(Array(unit.nodes.enumerated()), id: \.element.id) { index, node in
                nodeRow(node, unit: unit, index: index)
                    .id(node.id)
            }
        }
        .padding(.vertical, 8)
    }

    private func nodeRow(_ node: LessonNode, unit: LessonUnit, index: Int) -> some View {
        let unlocked = gameStore.isNodeUnlocked(courseId: course.id, nodeId: node.id, orderedIds: orderedIds)
        let done = gameStore.isLessonCompleted(courseId: course.id, nodeId: node.id)
        let current = gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds) == node.id
        let score = gameStore.scoreLabel(courseId: course.id, nodeId: node.id)
        let goodScore = gameStore.hasGoodScore(courseId: course.id, nodeId: node.id)
        let offset: CGFloat = [0, 46, 70, 46, 0, -46][index % 6]
        let size: CGFloat = current ? 86 : 74

        return VStack(spacing: 8) {
            if current {
                Text(profile.text(.startLesson).uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.path)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(GameTheme.card)
                    .clipShape(Capsule())
            }
            Button {
                guard unlocked else { return }
                if gameStore.hearts <= 0 && !done {
                    showHeartsAlert = true
                    return
                }
                activeNode = node
            } label: {
                Group {
                    if done {
                        Image("PathStar")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size, height: size)
                    } else {
                        ZStack {
                            Circle()
                                .fill(unlocked ? GameTheme.path : GameTheme.locked)
                                .frame(width: size, height: size)
                            Image(levelIconName(for: unit.level))
                                .resizable()
                                .scaledToFit()
                                .frame(width: size * 0.70, height: size * 0.70)
                                .opacity(unlocked ? 1 : 0.42)
                            if !unlocked {
                                Image(systemName: "lock.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(5)
                                    .background(Color.black.opacity(0.45))
                                    .clipShape(Circle())
                                    .offset(x: size * 0.28, y: size * 0.28)
                            }
                        }
                    }
                }
                .shadow(color: (unlocked || done ? GameTheme.pathDark : .black).opacity(0.45), radius: 0, y: 6)
            }
            .disabled(!unlocked)
            Text(node.title)
                .font(.caption.bold())
                .foregroundStyle(unlocked ? GameTheme.text : GameTheme.muted)
            if let score {
                Text(score)
                    .font(.caption.bold())
                    .foregroundStyle(goodScore ? .white : GameTheme.muted)
            }
        }
        .offset(x: offset)
        .padding(.vertical, 4)
    }

    private var currentLevelIcon: String {
        let currentId = gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds)
        let unit = units.first { unit in unit.nodes.contains { $0.id == currentId } } ?? units.first
        return levelIconName(for: unit?.level ?? "A1")
    }

    private func levelIconName(for level: String) -> String {
        switch ExamScoreMapper.cefrBase(from: level) {
        case "A2": return "LevelDog"
        case "B1": return "LevelTurtle"
        case "B2": return "LevelLion"
        case "C1", "C2": return "LevelRocket"
        default: return "LevelFish"
        }
    }

    private var examFooter: some View {
        HStack {
            Image(systemName: "graduationcap.fill")
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.text(.officialExamTrack))
                    .font(.headline)
                Text(profile.text(.officialExamTrackHint))
                    .font(.caption)
                    .foregroundStyle(GameTheme.muted)
            }
            Spacer()
        }
        .foregroundStyle(GameTheme.text)
        .padding()
        .background(GameTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 24)
    }
}
