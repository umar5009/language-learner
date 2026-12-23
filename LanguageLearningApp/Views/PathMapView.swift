import SwiftUI

struct PathMapView: View {
    let course: LanguageCourse
    var walkCue: Int = 0
    let onSelect: (LessonNode) -> Void
    let onHeartsEmpty: () -> Void

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var flagNodeId: String?
    @State private var walkFrom: CGPoint?
    @State private var walkTo: CGPoint?
    @State private var walkT: CGFloat = 1
    @State private var isWalking = false
    @State private var flagPlanted = true
    @State private var idleBob = false
    @State private var mapWidth: CGFloat = 390
    @State private var badgePop = false
    @State private var gemBob = false
    @State private var prizeBurstId: String?
    @State private var prizeBurstAmount = 0

    private var units: [LessonUnit] { LessonPathBuilder.units(for: course) }
    private var orderedIds: [String] { LessonPathBuilder.orderedNodeIds(for: course) }
    private var currentId: String? { gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds) }
    private var firstStageFinalId: String? { units.first?.nodes.last?.id }
    private var prizes: [PathPrize] { PathPrizeCatalog.prizes(for: course) }
    private var nextPrizeId: String? { PathPrizeCatalog.nextPrize(for: course, claimed: gameStore.claimedPrizes)?.id }

    private let bannerHeight: CGFloat = 78
    private var loopHeight: CGFloat { mapWidth > 700 ? 368 : 328 }

    var body: some View {
        let layout = PathMapLayout(width: mapWidth, units: units, bannerHeight: bannerHeight, loopHeight: loopHeight)
        ZStack(alignment: .topLeading) {
            PathMapBackground(height: layout.totalHeight)
            trail(layout)
            VStack(spacing: 0) {
                Color.clear.frame(height: 10)
                ForEach(Array(units.enumerated()), id: \.element.id) { unitIndex, unit in
                    unitBanner(unit)
                        .frame(height: bannerHeight)
                        .padding(.horizontal, 16)
                    Color.clear.frame(height: 6)
                    UnitCircleLayout(
                        width: mapWidth,
                        height: loopHeight,
                        unitIndex: unitIndex,
                        nodeCount: unit.nodes.count
                    ) {
                        ForEach(Array(unit.nodes.enumerated()), id: \.element.id) { _, node in
                            nodeView(node, unit: unit)
                                .id(node.id)
                        }
                    }
                    .frame(width: mapWidth, height: loopHeight)
                    Color.clear.frame(height: 8)
                }
            }
            prizeLayer(layout)
            flagLayer(layout)
            firstStageBadge(layout)
            prizeRewardBanner
        }
        .background(
            GeometryReader { geo in
                Color.clear
                    .onAppear { mapWidth = geo.size.width }
                    .onChange(of: geo.size.width) { _, width in mapWidth = width }
            }
        )
        .onAppear {
            settleFlag(animated: true)
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                idleBob = true
            }
            if showFirstStageBadge {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.62)) {
                    badgePop = true
                }
            }
            withAnimation(.easeInOut(duration: 0.85).repeatForever(autoreverses: true)) {
                gemBob = true
            }
            claimReachedPrizes()
        }
        .onChange(of: walkCue) { _, _ in
            settleFlag(animated: true)
            claimReachedPrizes()
            if showFirstStageBadge {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.62)) {
                    badgePop = true
                }
            }
        }
    }

    private var showFirstStageBadge: Bool {
        guard let firstStageFinalId else { return false }
        return currentId == firstStageFinalId
            || gameStore.isLessonCompleted(courseId: course.id, nodeId: firstStageFinalId)
    }

    private func trail(_ layout: PathMapLayout) -> some View {
        let points = layout.trailPoints
        return ZStack {
            trailStroke(points, color: Color(red: 0.86, green: 0.74, blue: 0.42), width: 16)
            trailStroke(points, color: Color(red: 0.98, green: 0.93, blue: 0.74), width: 8)
            if let currentId, let currentIndex = orderedIds.firstIndex(of: currentId), currentIndex > 0 {
                let walked = layout.trailPoints(through: currentId)
                trailStroke(walked, color: Color(red: 0.98, green: 0.72, blue: 0.22), width: 7)
            }
        }
        .allowsHitTesting(false)
    }

    private func trailStroke(_ points: [CGPoint], color: Color, width: CGFloat) -> some View {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
        }
        .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private func unitBanner(_ unit: LessonUnit) -> some View {
        let unitScore = gameStore.unitScoreLabel(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        return HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("\(profile.text(.unit).uppercased()) \(unit.index)  ·  \(unit.level)")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.9))
                Text(unit.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .lineLimit(2)
                if let unitScore {
                    Text(unitScore)
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            LinearGradient(colors: [Color(red: 0.18, green: 0.52, blue: 0.38), Color(red: 0.12, green: 0.38, blue: 0.30)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func nodeView(_ node: LessonNode, unit: LessonUnit) -> some View {
        let unlocked = gameStore.isNodeUnlocked(courseId: course.id, nodeId: node.id, orderedIds: orderedIds)
        let done = gameStore.isLessonCompleted(courseId: course.id, nodeId: node.id)
        let current = currentId == node.id
        let score = gameStore.scoreLabel(courseId: course.id, nodeId: node.id)
        let size: CGFloat = current ? 54 : 46

        return VStack(spacing: 3) {
            if current && !isWalking {
                Text(profile.text(.startLesson).uppercased())
                    .font(.caption2.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.38, blue: 0.28))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.92))
                    .clipShape(Capsule())
            } else {
                Color.clear.frame(height: 16)
            }
            Button {
                guard unlocked else { return }
                if !gameStore.canAffordQuestion && !done {
                    onHeartsEmpty()
                    return
                }
                onSelect(node)
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.92))
                        .frame(width: size + 8, height: size + 8)
                    if current {
                        Circle()
                            .stroke(GameTheme.gold, lineWidth: 4)
                            .frame(width: size + 10, height: size + 10)
                            .scaleEffect(idleBob ? 1.05 : 0.97)
                    }
                    Circle()
                        .fill(done ? Color(red: 0.98, green: 0.72, blue: 0.22) : (unlocked ? Color(red: 0.22, green: 0.68, blue: 0.42) : Color(red: 0.55, green: 0.60, blue: 0.64)))
                        .frame(width: size, height: size)
                    if done {
                        Image("PathStar")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size * 0.62, height: size * 0.62)
                    } else if !unlocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                    } else if current {
                        Circle()
                            .fill(Color.white.opacity(0.28))
                            .frame(width: 14, height: 14)
                    }
                }
                .shadow(color: .black.opacity(0.22), radius: 0, y: 4)
            }
            .disabled(!unlocked)
            Text(node.title)
                .font(.caption2.bold())
                .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.18))
            if let score {
                Text(score)
                    .font(.caption2.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.18).opacity(0.75))
            }
        }
        .frame(width: 88)
    }

    private func flagLayer(_ layout: PathMapLayout) -> some View {
        let resting = layout.center(for: flagNodeId ?? currentId ?? orderedIds.first ?? "")
        let point: CGPoint = {
            if isWalking, let walkFrom, let walkTo {
                return PathMapLayout.point(from: walkFrom, to: walkTo, t: walkT)
            }
            return resting
        }()

        return PathFlagIcon(planted: flagPlanted)
            .position(x: point.x + 20, y: point.y - 30)
            .allowsHitTesting(false)
    }

    private func firstStageBadge(_ layout: PathMapLayout) -> some View {
        Group {
            if showFirstStageBadge, let firstStageFinalId {
                let center = layout.center(for: firstStageFinalId)
                let side: CGFloat = center.x < mapWidth / 2 ? 58 : -58
                LearnerAvatarView(
                    skinIndex: profile.avatarSkinIndex,
                    outfitIndex: profile.avatarOutfitIndex,
                    size: 58
                )
                .scaleEffect(badgePop ? 1 : 0.4)
                .position(x: center.x + side, y: center.y - 4)
            }
        }
        .allowsHitTesting(false)
    }

    private func prizeLayer(_ layout: PathMapLayout) -> some View {
        ZStack {
            ForEach(prizes) { prize in
                let point = layout.prizePoint(after: prize.afterNodeId)
                let claimed = gameStore.isPrizeClaimed(prize.id)
                PathPrizeBadge(
                    prize: prize,
                    claimed: claimed,
                    livesRemaining: gameStore.gems,
                    showLives: prize.id == nextPrizeId,
                    bob: gemBob
                )
                .position(x: point.x, y: point.y)
            }
        }
        .allowsHitTesting(false)
    }

    private var prizeRewardBanner: some View {
        Group {
            if let prizeBurstId, prizeBurstAmount > 0 {
                HStack(spacing: 8) {
                    Image(prizes.first { $0.id == prizeBurstId }?.imageName ?? "PrizeGemRuby")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                    Text("+\(prizeBurstAmount) gems")
                        .font(.headline.bold())
                        .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.18))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.94))
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.16), radius: 8, y: 3)
                .position(x: mapWidth / 2, y: 28)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .allowsHitTesting(false)
    }

    private func claimReachedPrizes() {
        for prize in prizes {
            guard gameStore.isLessonCompleted(courseId: course.id, nodeId: prize.afterNodeId) else { continue }
            let gained = gameStore.claimPrize(prize.id, reward: prize.reward)
            if gained > 0 {
                prizeBurstId = prize.id
                prizeBurstAmount = gained
                AnswerSoundPlayer.shared.playGoal()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        if prizeBurstId == prize.id {
                            prizeBurstId = nil
                            prizeBurstAmount = 0
                        }
                    }
                }
            }
        }
    }

    private func settleFlag(animated: Bool) {
        guard let currentId else { return }
        let stored = UserDefaults.standard.string(forKey: walkerKey)
        let startId = flagNodeId ?? stored ?? currentId
        if animated, startId != currentId, orderedIds.contains(startId) {
            walk(from: startId, to: currentId)
        } else {
            flagNodeId = currentId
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
            flagNodeId = endId
            UserDefaults.standard.set(endId, forKey: walkerKey)
            return
        }
        isWalking = true
        flagPlanted = false
        flagNodeId = startId
        AnswerSoundPlayer.shared.playWalk()
        walkHop(fromIndex: startIndex, toIndex: endIndex)
    }

    private func walkHop(fromIndex: Int, toIndex: Int) {
        let layout = PathMapLayout(width: mapWidth, units: units, bannerHeight: bannerHeight, loopHeight: loopHeight)
        let fromId = orderedIds[fromIndex]
        let nextIndex = fromIndex + 1
        let nextId = orderedIds[nextIndex]
        walkFrom = layout.center(for: fromId)
        walkTo = layout.center(for: nextId)
        walkT = 0
        flagNodeId = fromId
        withAnimation(.easeInOut(duration: 0.9)) {
            walkT = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.92) {
            flagNodeId = nextId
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
}

private struct UnitCircleLayout: Layout {
    var width: CGFloat
    var height: CGFloat
    var unitIndex: Int
    var nodeCount: Int

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (index, subview) in subviews.enumerated() {
            let point = PathMapLayout.localPoint(
                width: width,
                height: height,
                unitIndex: unitIndex,
                nodeIndex: index,
                nodeCount: nodeCount
            )
            subview.place(
                at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y),
                anchor: .center,
                proposal: ProposedViewSize(width: 88, height: 92)
            )
        }
    }
}

private struct PathFlagIcon: View {
    var planted: Bool
    @State private var wave = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Capsule()
                .fill(Color.white)
                .frame(width: 3, height: 28)
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 18, y: 5))
                path.addLine(to: CGPoint(x: 0, y: 12))
                path.closeSubpath()
            }
            .fill(GameTheme.gold)
            .frame(width: 18, height: 12)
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
    let loopHeight: CGFloat

    var totalHeight: CGFloat {
        var y: CGFloat = 10
        for _ in units {
            y += bannerHeight + 6 + loopHeight + 8
        }
        return y + 8
    }

    var trailPoints: [CGPoint] {
        var points: [CGPoint] = []
        for (unitIndex, unit) in units.enumerated() {
            for nodeIndex in unit.nodes.indices {
                let center = center(unitIndex: unitIndex, nodeIndex: nodeIndex, nodeCount: unit.nodes.count)
                if let previous = points.last {
                    points.append(contentsOf: Self.curve(from: previous, to: center).dropFirst())
                } else {
                    points.append(center)
                }
            }
        }
        return points
    }

    func trailPoints(through nodeId: String) -> [CGPoint] {
        var points: [CGPoint] = []
        for (unitIndex, unit) in units.enumerated() {
            for (nodeIndex, node) in unit.nodes.enumerated() {
                let center = center(unitIndex: unitIndex, nodeIndex: nodeIndex, nodeCount: unit.nodes.count)
                if let previous = points.last {
                    points.append(contentsOf: Self.curve(from: previous, to: center).dropFirst())
                } else {
                    points.append(center)
                }
                if node.id == nodeId { return points }
            }
        }
        return points
    }

    func center(for nodeId: String) -> CGPoint {
        for (unitIndex, unit) in units.enumerated() {
            if let nodeIndex = unit.nodes.firstIndex(where: { $0.id == nodeId }) {
                return center(unitIndex: unitIndex, nodeIndex: nodeIndex, nodeCount: unit.nodes.count)
            }
        }
        return CGPoint(x: width / 2, y: 80)
    }

    func prizePoint(after nodeId: String) -> CGPoint {
        for (unitIndex, unit) in units.enumerated() {
            if let nodeIndex = unit.nodes.firstIndex(where: { $0.id == nodeId }) {
                let node = center(unitIndex: unitIndex, nodeIndex: nodeIndex, nodeCount: unit.nodes.count)
                let unitY = 10 + CGFloat(unitIndex) * (bannerHeight + 6 + loopHeight + 8) + bannerHeight + 6 + loopHeight / 2
                let dx = node.x - width / 2
                let dy = node.y - unitY
                let length = max(hypot(dx, dy), 1)
                var x: CGFloat
                var y: CGFloat
                if abs(dx) < 28 {
                    x = node.x + (unitIndex.isMultiple(of: 2) ? 64 : -64)
                    y = node.y + 6
                } else {
                    x = node.x + dx / length * 56
                    y = node.y + dy / length * 50
                }
                x = min(max(x, 34), width - 34)
                return CGPoint(x: x, y: y)
            }
        }
        return CGPoint(x: width / 2, y: 80)
    }

    private func center(unitIndex: Int, nodeIndex: Int, nodeCount: Int) -> CGPoint {
        let local = Self.localPoint(
            width: width,
            height: loopHeight,
            unitIndex: unitIndex,
            nodeIndex: nodeIndex,
            nodeCount: nodeCount
        )
        let y = 10 + CGFloat(unitIndex) * (bannerHeight + 6 + loopHeight + 8) + bannerHeight + 6
        return CGPoint(x: local.x, y: y + local.y)
    }

    static func localPoint(width: CGFloat, height: CGFloat, unitIndex: Int, nodeIndex: Int, nodeCount: Int) -> CGPoint {
        let count = max(nodeCount, 1)
        let clockwise = unitIndex.isMultiple(of: 2)
        let start = -CGFloat.pi / 2
        let step = (2 * CGFloat.pi) / CGFloat(count)
        let angle = clockwise ? start + CGFloat(nodeIndex) * step : start - CGFloat(nodeIndex) * step
        let insetTop: CGFloat = 52
        let insetBottom: CGFloat = 40
        let usable = max(height - insetTop - insetBottom, 120)
        let radiusX = min(width * 0.26, 108)
        let radiusY = usable * 0.42
        return CGPoint(
            x: width / 2 + cos(angle) * radiusX,
            y: insetTop + usable / 2 + sin(angle) * radiusY
        )
    }

    static func curve(from: CGPoint, to: CGPoint) -> [CGPoint] {
        let mid = CGPoint(x: (from.x + to.x) / 2, y: (from.y + to.y) / 2)
        let dx = to.x - from.x
        let dy = to.y - from.y
        let bulge: CGFloat = 18
        let length = max(hypot(dx, dy), 1)
        let control = CGPoint(x: mid.x - dy / length * bulge, y: mid.y + dx / length * bulge)
        return (0...8).map { step in
            point(from: from, to: to, control: control, t: CGFloat(step) / 8)
        }
    }

    static func point(from: CGPoint, to: CGPoint, t: CGFloat) -> CGPoint {
        let samples = curve(from: from, to: to)
        let scaled = t * CGFloat(samples.count - 1)
        let index = min(Int(scaled), samples.count - 2)
        let local = scaled - CGFloat(index)
        let a = samples[index]
        let b = samples[index + 1]
        return CGPoint(x: a.x + (b.x - a.x) * local, y: a.y + (b.y - a.y) * local)
    }

    private static func point(from: CGPoint, to: CGPoint, control: CGPoint, t: CGFloat) -> CGPoint {
        let u = 1 - t
        return CGPoint(
            x: u * u * from.x + 2 * u * t * control.x + t * t * to.x,
            y: u * u * from.y + 2 * u * t * control.y + t * t * to.y
        )
    }
}
