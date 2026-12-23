import SwiftUI

struct PathMapView: View {
    let course: LanguageCourse
    var walkCue: Int = 0
    let onSelect: (LessonNode) -> Void
    let onHeartsEmpty: () -> Void

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var walkerNodeId: String?
    @State private var walkFrom: CGPoint?
    @State private var walkTo: CGPoint?
    @State private var walkT: CGFloat = 1
    @State private var isWalking = false
    @State private var flagPlanted = true
    @State private var idleBob = false
    @State private var mapWidth: CGFloat = 390

    private var units: [LessonUnit] { LessonPathBuilder.units(for: course) }
    private var orderedIds: [String] { LessonPathBuilder.orderedNodeIds(for: course) }
    private var currentId: String? { gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds) }

    private let bannerHeight: CGFloat = 108
    private let rowHeight: CGFloat = 136

    var body: some View {
        let layout = PathMapLayout(width: mapWidth, units: units, bannerHeight: bannerHeight, rowHeight: rowHeight)
        ZStack(alignment: .topLeading) {
            trail(layout)
            VStack(spacing: 0) {
                Color.clear.frame(height: 8)
                ForEach(Array(units.enumerated()), id: \.element.id) { unitIndex, unit in
                    unitBanner(unit)
                        .frame(height: bannerHeight)
                        .padding(.horizontal, 16)
                    Color.clear.frame(height: 12)
                    ForEach(Array(unit.nodes.enumerated()), id: \.element.id) { nodeIndex, node in
                        nodeRow(node, unit: unit, alignLeft: globalIndex(unitIndex: unitIndex, nodeIndex: nodeIndex).isMultiple(of: 2))
                            .frame(height: rowHeight)
                            .id(node.id)
                    }
                    Color.clear.frame(height: 10)
                }
            }
            walkerLayer(layout)
        }
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear { mapWidth = geo.size.width }
                    .onChange(of: geo.size.width) { _, width in mapWidth = width }
            }
        )
        .onAppear {
            settleWalker(animated: true)
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                idleBob = true
            }
        }
        .onChange(of: walkCue) { _, _ in
            settleWalker(animated: true)
        }
    }

    private func globalIndex(unitIndex: Int, nodeIndex: Int) -> Int {
        units.prefix(unitIndex).reduce(0) { $0 + $1.nodes.count } + nodeIndex
    }

    private func trail(_ layout: PathMapLayout) -> some View {
        let points = layout.orderedCenters
        return ZStack {
            trailStroke(points, color: Color(red: 0.18, green: 0.24, blue: 0.34), width: 22)
            trailStroke(points, color: Color(red: 0.28, green: 0.36, blue: 0.48), width: 14)
            if let currentId, let currentIndex = orderedIds.firstIndex(of: currentId), currentIndex > 0 {
                trailStroke(Array(points.prefix(currentIndex + 1)), color: GameTheme.path.opacity(0.85), width: 10)
            }
            ForEach(Array(layout.stepDots.enumerated()), id: \.offset) { _, dot in
                Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 7, height: 7)
                    .position(dot)
            }
        }
        .allowsHitTesting(false)
    }

    private func trailStroke(_ points: [CGPoint], color: Color, width: CGFloat) -> some View {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for index in 1..<points.count {
                let from = points[index - 1]
                let to = points[index]
                path.addQuadCurve(to: to, control: PathMapLayout.control(from: from, to: to))
            }
        }
        .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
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
            Image(unitGood ? "PathStar" : levelIconName(for: unit.level))
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
        }
        .padding(16)
        .background(
            LinearGradient(colors: [GameTheme.path, GameTheme.pathDark], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func nodeRow(_ node: LessonNode, unit: LessonUnit, alignLeft: Bool) -> some View {
        HStack {
            if alignLeft {
                nodeView(node, unit: unit)
                Spacer(minLength: 0)
            } else {
                Spacer(minLength: 0)
                nodeView(node, unit: unit)
            }
        }
        .padding(.horizontal, 28)
    }

    private func nodeView(_ node: LessonNode, unit: LessonUnit) -> some View {
        let unlocked = gameStore.isNodeUnlocked(courseId: course.id, nodeId: node.id, orderedIds: orderedIds)
        let done = gameStore.isLessonCompleted(courseId: course.id, nodeId: node.id)
        let current = currentId == node.id
        let score = gameStore.scoreLabel(courseId: course.id, nodeId: node.id)
        let goodScore = gameStore.hasGoodScore(courseId: course.id, nodeId: node.id)
        let size: CGFloat = current ? 78 : 68

        return VStack(spacing: 6) {
            if current && !isWalking {
                Text(profile.text(.startLesson).uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.path)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(GameTheme.card)
                    .clipShape(Capsule())
            } else {
                Color.clear.frame(height: 24)
            }
            Button {
                guard unlocked else { return }
                if gameStore.hearts <= 0 && !done {
                    onHeartsEmpty()
                    return
                }
                onSelect(node)
            } label: {
                ZStack {
                    if current {
                        Circle()
                            .stroke(GameTheme.gold.opacity(0.9), lineWidth: 4)
                            .frame(width: size + 12, height: size + 12)
                            .scaleEffect(idleBob ? 1.06 : 0.96)
                    }
                    if done {
                        Image("PathStar")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size, height: size)
                    } else {
                        Circle()
                            .fill(unlocked ? GameTheme.path : GameTheme.locked)
                            .frame(width: size, height: size)
                        Image(levelIconName(for: unit.level))
                            .resizable()
                            .scaledToFit()
                            .frame(width: size * 0.68, height: size * 0.68)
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
        .frame(width: 120)
    }

    private func walkerLayer(_ layout: PathMapLayout) -> some View {
        let resting = layout.center(for: walkerNodeId ?? currentId ?? orderedIds.first ?? "")
        let point: CGPoint = {
            if isWalking, let walkFrom, let walkTo {
                return PathMapLayout.point(from: walkFrom, to: walkTo, t: walkT)
            }
            return resting
        }()
        let facingRight = (walkTo?.x ?? point.x) >= (walkFrom?.x ?? point.x)
        let bob = isWalking ? sin(walkT * .pi * 8) * 7 : (idleBob ? -4.0 : 2.0)
        let side: CGFloat = point.x < mapWidth / 2 ? 52 : -52

        return ZStack {
            PathFlagIcon(planted: flagPlanted)
                .position(x: point.x + (point.x < mapWidth / 2 ? 34 : -34), y: point.y - 58)
            Image(levelIconName(for: levelForWalker))
                .resizable()
                .scaledToFit()
                .frame(width: 58, height: 58)
                .scaleEffect(x: facingRight ? 1 : -1, y: 1)
                .rotationEffect(.degrees(isWalking ? (facingRight ? 8 : -8) : 0))
                .shadow(color: .black.opacity(0.35), radius: 6, y: 4)
                .position(x: point.x + side, y: point.y - 18 + bob)
        }
        .allowsHitTesting(false)
    }

    private var levelForWalker: String {
        let id = walkerNodeId ?? currentId
        let unit = units.first { unit in unit.nodes.contains { $0.id == id } } ?? units.first
        return unit?.level ?? "A1"
    }

    private func settleWalker(animated: Bool) {
        guard let currentId else { return }
        let stored = UserDefaults.standard.string(forKey: walkerKey)
        let startId = walkerNodeId ?? stored ?? currentId
        if animated, startId != currentId, orderedIds.contains(startId) {
            walk(from: startId, to: currentId)
        } else {
            walkerNodeId = currentId
            isWalking = false
            walkT = 1
            flagPlanted = true
            UserDefaults.standard.set(currentId, forKey: walkerKey)
        }
    }

    private func walk(from startId: String, to endId: String) {
        guard let startIndex = orderedIds.firstIndex(of: startId),
              let endIndex = orderedIds.firstIndex(of: endId),
              startIndex < endIndex else {
            walkerNodeId = endId
            UserDefaults.standard.set(endId, forKey: walkerKey)
            return
        }
        isWalking = true
        flagPlanted = false
        walkerNodeId = startId
        AnswerSoundPlayer.shared.playWalk()
        walkHop(fromIndex: startIndex, toIndex: endIndex)
    }

    private func walkHop(fromIndex: Int, toIndex: Int) {
        let layout = PathMapLayout(width: mapWidth, units: units, bannerHeight: bannerHeight, rowHeight: rowHeight)
        let fromId = orderedIds[fromIndex]
        let nextIndex = fromIndex + 1
        let nextId = orderedIds[nextIndex]
        walkFrom = layout.center(for: fromId)
        walkTo = layout.center(for: nextId)
        walkT = 0
        walkerNodeId = fromId
        withAnimation(.easeInOut(duration: 1.15)) {
            walkT = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.18) {
            walkerNodeId = nextId
            if nextIndex < toIndex {
                AnswerSoundPlayer.shared.playWalk()
                walkHop(fromIndex: nextIndex, toIndex: toIndex)
            } else {
                isWalking = false
                walkFrom = nil
                walkTo = nil
                withAnimation(.spring(response: 0.38, dampingFraction: 0.55)) {
                    flagPlanted = true
                }
                AnswerSoundPlayer.shared.playFlag()
                UserDefaults.standard.set(nextId, forKey: walkerKey)
            }
        }
    }

    private var walkerKey: String {
        "path.walker.\(course.id).v1"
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
}

private struct PathFlagIcon: View {
    var planted: Bool
    @State private var wave = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(0.9))
                .frame(width: 3.5, height: 36)
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 22, y: 6))
                path.addLine(to: CGPoint(x: 0, y: 14))
                path.closeSubpath()
            }
            .fill(GameTheme.gold)
            .frame(width: 22, height: 14)
            .rotationEffect(.degrees(wave ? 10 : -6), anchor: .leading)
            .offset(y: 2)
        }
        .scaleEffect(planted ? 1 : 0.92)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
                wave = true
            }
        }
    }
}

private struct PathMapLayout {
    let width: CGFloat
    let units: [LessonUnit]
    let bannerHeight: CGFloat
    let rowHeight: CGFloat

    var orderedCenters: [CGPoint] {
        units.flatMap { unit in unit.nodes.map { center(for: $0.id) } }
    }

    var stepDots: [CGPoint] {
        let points = orderedCenters
        var dots: [CGPoint] = []
        guard points.count > 1 else { return dots }
        for index in 1..<points.count {
            let from = points[index - 1]
            let to = points[index]
            for step in 1...3 {
                dots.append(Self.point(from: from, to: to, t: CGFloat(step) / 4))
            }
        }
        return dots
    }

    func center(for nodeId: String) -> CGPoint {
        var y: CGFloat = 8
        var global = 0
        for unit in units {
            y += bannerHeight + 12
            for node in unit.nodes {
                if node.id == nodeId {
                    return CGPoint(x: x(for: global), y: y + 62)
                }
                y += rowHeight
                global += 1
            }
            y += 10
        }
        return CGPoint(x: width / 2, y: 80)
    }

    private func x(for globalIndex: Int) -> CGFloat {
        let left: CGFloat = 88
        let right = max(left, width - 88)
        return globalIndex.isMultiple(of: 2) ? left : right
    }

    static func control(from: CGPoint, to: CGPoint) -> CGPoint {
        let mid = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
        let bow: CGFloat = from.x < to.x ? 42 : -42
        return CGPoint(x: mid.x + bow, y: mid.y)
    }

    static func point(from: CGPoint, to: CGPoint, t: CGFloat) -> CGPoint {
        let control = control(from: from, to: to)
        let u = 1 - t
        return CGPoint(
            x: u * u * from.x + 2 * u * t * control.x + t * t * to.x,
            y: u * u * from.y + 2 * u * t * control.y + t * t * to.y
        )
    }
}
