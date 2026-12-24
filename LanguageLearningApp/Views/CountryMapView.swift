import SwiftUI

struct CountryMapView: View {
    let course: LanguageCourse
    var walkCue: Int = 0
    let onSelectUnit: (LessonUnit) -> Void
    let onHeartsEmpty: () -> Void

    @EnvironmentObject var gameStore: GameStore

    @State private var mapScale: CGFloat = 1
    @State private var mapShift = CGSize.zero
    @State private var cloudShift: CGFloat = 0
    @State private var pulse = false
    @State private var litStops = 0
    @State private var calloutIn = false
    @State private var prizeBurst: String?
    @State private var gemBob = false
    @State private var markerStep = 0
    @State private var isWalking = false
    @State private var walkStep: CGFloat = 0
    @State private var stagePulse = false

    private var prizes: [PathPrize] { PathPrizeCatalog.prizes(for: course) }
    private var nextPrizeId: String? { PathPrizeCatalog.nextPrize(for: course, claimed: gameStore.claimedPrizes)?.id }

    private var units: [LessonUnit] { LessonPathBuilder.units(for: course) }
    private var plan: CountryMapPlan { CountryMapCatalog.plan(for: course.id) }
    private var orderedIds: [String] { LessonPathBuilder.orderedNodeIds(for: course) }
    private var currentNodeId: String? { gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds) }
    private var currentUnitIndex: Int {
        guard let currentNodeId,
              let unit = units.first(where: { $0.nodes.contains(where: { $0.id == currentNodeId }) }) else {
            return max(units.count - 1, 0)
        }
        return max(unit.index - 1, 0)
    }

    var body: some View {
        GeometryReader { geo in
            let rect = fittedImageRect(in: geo.size)
            ZStack {
                Color(red: 0.62, green: 0.78, blue: 0.86)
                ZStack {
                    Image(plan.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()

                    pathLayer(rect: rect)

                    ForEach(Array(plan.stops.prefix(units.count).enumerated()), id: \.element.id) { index, stop in
                        cityNode(index: index, stop: stop, rect: rect)
                    }

                    if isWalking {
                        walkingMarker(rect: rect)
                    }

                    if plan.stops.indices.contains(currentUnitIndex), !isWalking {
                        currentCallout(stop: plan.stops[currentUnitIndex], rect: rect, canvas: geo.size)
                            .opacity(calloutIn ? 1 : 0)
                            .offset(y: calloutIn ? 0 : 12)
                    }
                }
                .scaleEffect(mapScale)
                .offset(mapShift)

                driftingClouds(in: geo.size)

                if let prizeBurst {
                    HStack(spacing: 8) {
                        Image(PathPrizeCatalog.nextPrize(for: course, claimed: gameStore.claimedPrizes)?.imageName ?? "PrizeGemRuby")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 26, height: 26)
                        Text(prizeBurst)
                            .font(.headline.bold())
                            .foregroundStyle(Color(red: 0.12, green: 0.28, blue: 0.24))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.white.opacity(0.94))
                    .clipShape(Capsule())
                    .position(x: geo.size.width / 2, y: 28)
                }
            }
            .clipped()
        }
        .onAppear {
            gameStore.reconcileCityStages(
                courseId: course.id,
                units: units.map { ($0.id, $0.nodes.map(\.id)) }
            )
            startAnimations()
            let cleared = completedStep
            if let stored = UserDefaults.standard.object(forKey: markerKey) as? Int {
                markerStep = min(max(stored, 0), totalSteps)
            } else if cleared > 0 {
                markerStep = cleared - 1
            } else {
                markerStep = 0
            }
            walkStep = CGFloat(markerStep)
            claimReachedPrizes()
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.9) {
                settleMarker(animated: true)
            }
        }
        .onChange(of: walkCue) { _, _ in
            lightCompletedStops()
            settleMarker(animated: true)
            if !isWalking {
                claimReachedPrizes()
            }
        }
    }

    private func cityNode(index: Int, stop: MapCityStop, rect: CGRect) -> some View {
        let unit = units[index]
        let completed = unitCompleted(unit)
        let current = index == currentUnitIndex && !isWalking
        let starHere = !isWalking && markerStep == index && !completed
        let unlocked = unitUnlocked(unit)
        let lit = completed && index < litStops
        let earnedStars = gameStore.unitStars(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        let point = point(for: stop, in: rect)

        return Button {
            guard unlocked else { return }
            if !gameStore.canAffordQuestion && !completed {
                onHeartsEmpty()
                return
            }
            onSelectUnit(unit)
        } label: {
            VStack(spacing: 3) {
                Text(stop.name.uppercased())
                    .font(.system(size: 8, weight: .heavy))
                    .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.24))
                    .lineLimit(1)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.92))
                    .clipShape(Capsule())
                ZStack {
                    if starHere {
                        ForEach(0..<3, id: \.self) { ring in
                            Circle()
                                .stroke(Color.orange.opacity(0.45 - Double(ring) * 0.12), lineWidth: 2)
                                .frame(width: 54 + CGFloat(ring) * 16, height: 54 + CGFloat(ring) * 16)
                                .scaleEffect(pulse ? 1.12 : 0.92)
                                .opacity(pulse ? 0.25 : 0.8)
                        }
                    }
                    Circle()
                        .fill(Color.white)
                        .frame(width: current ? 52 : 40, height: current ? 52 : 40)
                    Circle()
                        .fill(nodeFill(completed: lit, current: current, unlocked: unlocked))
                        .frame(width: current ? 44 : 32, height: current ? 44 : 32)
                        .shadow(color: (lit ? Color.green : Color.orange).opacity(current || lit ? 0.45 : 0.18), radius: current ? 10 : 3, y: 2)
                    if lit {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundStyle(.white)
                    } else if starHere {
                        Image(systemName: "star.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                    } else if !unlocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    if let prize = stagePrize(for: unit) {
                        PathPrizeBadge(
                            prize: prize,
                            claimed: gameStore.isPrizeClaimed(prize.id),
                            livesRemaining: gameStore.gems,
                            showLives: prize.id == nextPrizeId,
                            bob: gemBob && current,
                            compact: true
                        )
                        .offset(x: current ? 26 : 20, y: current ? 18 : 14)
                        .scaleEffect(stagePulse && current ? 1.12 : 1)
                    }
                }
                if lit {
                    HStack(spacing: 1) {
                        ForEach(0..<3, id: \.self) { star in
                            Image(systemName: star < earnedStars ? "star.fill" : "star")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(star < earnedStars ? Color(red: 0.98, green: 0.76, blue: 0.16) : Color.white.opacity(0.85))
                        }
                    }
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.94))
                    .clipShape(Capsule())
                    .shadow(color: Color.orange.opacity(0.25), radius: 3, y: 1)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .position(x: point.x, y: point.y)
        .scaleEffect(lit || current ? 1 : 0.96)
        .animation(.spring(response: 0.45, dampingFraction: 0.62), value: litStops)
    }

    private func currentCallout(stop: MapCityStop, rect: CGRect, canvas: CGSize) -> some View {
        let x = canvas.width * 0.58
        let y = canvas.height - 72
        return VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.orange)
                Text("Current unit")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
            }
            Text(stop.name)
                .font(.headline.bold())
                .foregroundStyle(Color(red: 0.12, green: 0.18, blue: 0.20))
            Text(units.indices.contains(currentUnitIndex) ? units[currentUnitIndex].title : "Keep exploring \(course.name)")
                .font(.caption)
                .foregroundStyle(Color(red: 0.28, green: 0.36, blue: 0.38))
        }
        .padding(12)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.16), radius: 8, y: 3)
        .position(x: x, y: y)
        .allowsHitTesting(false)
    }

    private func pathLayer(rect: CGRect) -> some View {
        let points = plan.stops.prefix(units.count).map { point(for: $0, in: rect) }
        return ZStack {
            mapPath(points)
                .stroke(Color(red: 0.72, green: 0.52, blue: 0.16), style: StrokeStyle(lineWidth: 11, lineCap: .round, lineJoin: .round))
            mapPath(points)
                .stroke(Color(red: 0.99, green: 0.84, blue: 0.32), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
            if currentUnitIndex > 0 {
                mapPath(Array(points.prefix(currentUnitIndex + 1)))
                    .stroke(Color(red: 0.98, green: 0.72, blue: 0.18), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
            }
            ForEach(0..<max(points.count - 1, 0), id: \.self) { index in
                if index < litStops - 1 || (index < currentUnitIndex && index < litStops) {
                    let mid = midpoint(points[index], points[index + 1])
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color(red: 0.22, green: 0.72, blue: 0.38))
                        .shadow(color: Color.green.opacity(0.45), radius: 4)
                        .position(mid)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func driftingClouds(in size: CGSize) -> some View {
        ZStack {
            cloud.offset(x: -size.width * 0.28 + cloudShift, y: -size.height * 0.28)
            cloud.scaleEffect(0.8).offset(x: size.width * 0.22 - cloudShift * 0.6, y: -size.height * 0.08)
            cloud.scaleEffect(1.1).offset(x: -size.width * 0.05 + cloudShift * 0.4, y: size.height * 0.18)
        }
        .allowsHitTesting(false)
    }

    private var cloud: some View {
        HStack(spacing: -10) {
            Circle().frame(width: 28, height: 28)
            Circle().frame(width: 40, height: 40)
            Circle().frame(width: 26, height: 26)
        }
        .foregroundStyle(Color.white.opacity(0.55))
        .blur(radius: 0.4)
    }

    private func startAnimations() {
        mapScale = 1
        mapShift = .zero
        withAnimation(.easeInOut(duration: 7.5).repeatForever(autoreverses: true)) {
            mapScale = 1.08
            mapShift = CGSize(width: -10, height: -14)
        }
        withAnimation(.linear(duration: 16).repeatForever(autoreverses: true)) {
            cloudShift = 36
        }
        withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
            pulse = true
        }
        withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
            gemBob = true
        }
        withAnimation(.easeOut(duration: 0.45).delay(0.2)) {
            calloutIn = true
        }
        lightCompletedStops()
    }

    private func lightCompletedStops() {
        let completed = units.filter(unitCompleted).count
        litStops = 0
        guard completed > 0 else { return }
        for index in 1...completed {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28 * Double(index)) {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.62)) {
                    litStops = index
                }
            }
        }
    }

    private func unitCompleted(_ unit: LessonUnit) -> Bool {
        gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
    }

    private func unitUnlocked(_ unit: LessonUnit) -> Bool {
        guard let index = units.firstIndex(where: { $0.id == unit.id }) else { return false }
        if index == 0 { return true }
        return unitCompleted(units[index - 1])
    }

    private func nodeFill(completed: Bool, current: Bool, unlocked: Bool) -> Color {
        if completed { return Color(red: 0.18, green: 0.68, blue: 0.36) }
        if current { return Color(red: 0.98, green: 0.58, blue: 0.12) }
        if unlocked { return Color(red: 0.22, green: 0.56, blue: 0.74) }
        return Color(red: 0.42, green: 0.48, blue: 0.52)
    }

    private func fittedImageRect(in size: CGSize) -> CGRect {
        let imageAspect: CGFloat = 720.0 / 1280.0
        let viewAspect = size.width / max(size.height, 1)
        if viewAspect > imageAspect {
            let width = size.width
            let height = width / imageAspect
            return CGRect(x: 0, y: (size.height - height) / 2, width: width, height: height)
        }
        let height = size.height
        let width = height * imageAspect
        return CGRect(x: (size.width - width) / 2, y: 0, width: width, height: height)
    }

    private func point(for stop: MapCityStop, in rect: CGRect) -> CGPoint {
        CGPoint(x: rect.minX + stop.x * rect.width, y: rect.minY + stop.y * rect.height)
    }

    private func mapPath(_ points: [CGPoint]) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for index in 1..<points.count {
                let previous = points[index - 1]
                let current = points[index]
                let mid = midpoint(previous, current)
                path.addQuadCurve(to: current, control: CGPoint(x: mid.x, y: previous.y))
            }
        }
    }

    private func midpoint(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
        CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    private func stagePrize(for unit: LessonUnit) -> PathPrize? {
        let unitPrizes = prizes.filter { prize in unit.nodes.contains(where: { $0.id == prize.afterNodeId }) }
        return unitPrizes.first { !gameStore.isPrizeClaimed($0.id) } ?? unitPrizes.last
    }

    private var markerKey: String { "map.city.\(course.id).v1" }

    private var totalSteps: Int { max(units.count, 1) }

    private var completedStep: Int {
        var count = 0
        for unit in units {
            guard unitCompleted(unit) else { break }
            count += 1
        }
        return min(count, max(units.count - 1, 0))
    }

    private func settleMarker(animated: Bool) {
        let destination = completedStep
        if !animated {
            let stored = UserDefaults.standard.object(forKey: markerKey) as? Int ?? destination
            markerStep = min(max(stored, 0), totalSteps)
            walkStep = CGFloat(markerStep)
        }
        if markerStep < destination {
            walk(from: markerStep, to: destination)
        } else {
            markerStep = destination
            walkStep = CGFloat(destination)
            isWalking = false
            UserDefaults.standard.set(destination, forKey: markerKey)
            if animated {
                pulseCurrentStage()
            }
        }
    }

    private func walk(from start: Int, to end: Int) {
        guard start < end else {
            markerStep = end
            walkStep = CGFloat(end)
            isWalking = false
            UserDefaults.standard.set(end, forKey: markerKey)
            return
        }
        isWalking = true
        markerStep = start
        walkStep = CGFloat(start)
        let duration = min(1.8, 0.7 + Double(end - start) * 0.28)
        AnswerSoundPlayer.shared.playWalk()
        withAnimation(.easeInOut(duration: duration)) {
            walkStep = CGFloat(end)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.05) {
            markerStep = end
            walkStep = CGFloat(end)
            isWalking = false
            UserDefaults.standard.set(end, forKey: markerKey)
            pulseCurrentStage()
            claimReachedPrizes()
        }
    }

    private func pulseCurrentStage() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.55)) {
            stagePulse = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.easeOut(duration: 0.2)) {
                stagePulse = false
            }
        }
    }

    private func walkingMarker(rect: CGRect) -> some View {
        let point = pointForStep(isWalking ? walkStep : CGFloat(markerStep), rect: rect)
        return ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 52, height: 52)
            Circle()
                .fill(Color(red: 0.98, green: 0.58, blue: 0.12))
                .frame(width: 44, height: 44)
            Image(systemName: "star.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
        }
        .shadow(color: Color.orange.opacity(0.4), radius: 8, y: 2)
        .position(point)
        .allowsHitTesting(false)
    }

    private func pointForStep(_ step: CGFloat, rect: CGRect) -> CGPoint {
        let last = CGFloat(max(units.count - 1, 0))
        let clamped = min(max(step, 0), last)
        let lower = Int(floor(clamped))
        let upper = min(lower + 1, Int(last))
        let t = clamped - CGFloat(lower)
        if lower == upper { return pointForWholeStep(lower, rect: rect) }
        return curvePoint(from: lower, to: upper, t: t, rect: rect)
    }

    private func pointForWholeStep(_ step: Int, rect: CGRect) -> CGPoint {
        let last = max(units.count - 1, 0)
        let index = min(max(step, 0), last)
        guard plan.stops.indices.contains(index) else { return .zero }
        return point(for: plan.stops[index], in: rect)
    }

    private func curvePoint(from start: Int, to end: Int, t: CGFloat, rect: CGRect) -> CGPoint {
        guard plan.stops.indices.contains(start), plan.stops.indices.contains(end) else {
            return .zero
        }
        let a = point(for: plan.stops[start], in: rect)
        let b = point(for: plan.stops[end], in: rect)
        let control = CGPoint(x: midpoint(a, b).x, y: a.y)
        let u = 1 - t
        return CGPoint(
            x: u * u * a.x + 2 * u * t * control.x + t * t * b.x,
            y: u * u * a.y + 2 * u * t * control.y + t * t * b.y
        )
    }

    private func claimReachedPrizes() {
        for prize in PathPrizeCatalog.prizes(for: course) {
            guard gameStore.isLessonCompleted(courseId: course.id, nodeId: prize.afterNodeId) else { continue }
            let gained = gameStore.claimPrize(prize.id, reward: prize.reward)
            if gained > 0 {
                prizeBurst = "+\(gained) gems"
                let wait = AnswerSoundPlayer.shared.isPlayingMove ? 3.8 : 0
                DispatchQueue.main.asyncAfter(deadline: .now() + wait) {
                    AnswerSoundPlayer.shared.playGoal()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + wait + 1.6) {
                    if prizeBurst == "+\(gained) gems" {
                        prizeBurst = nil
                    }
                }
            }
        }
    }
}
