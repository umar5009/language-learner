import SwiftUI

struct PracticePathView: View {
    let course: LanguageCourse
    var refreshCue: Int = 0
    var levelLabel: String = "A1"
    var levelProgress: Double = 0
    let onSelectPractice: (LessonUnit) -> Void
    let onSelectBlockTest: (BlockSkillTest) -> Void
    let onSelectModuleExam: (ModuleExam) -> Void
    let onHeartsEmpty: () -> Void

    @EnvironmentObject var gameStore: GameStore

    @State private var prizeBurst: String?
    @State private var prizePlaysVideo = false
    @State private var jewelBoxOpening = false
    @State private var cachedUnits: [LessonUnit]
    @State private var cachedStops: [HomePathStop]

    init(
        course: LanguageCourse,
        refreshCue: Int = 0,
        levelLabel: String = "A1",
        levelProgress: Double = 0,
        onSelectPractice: @escaping (LessonUnit) -> Void,
        onSelectBlockTest: @escaping (BlockSkillTest) -> Void,
        onSelectModuleExam: @escaping (ModuleExam) -> Void,
        onHeartsEmpty: @escaping () -> Void
    ) {
        self.course = course
        self.refreshCue = refreshCue
        self.levelLabel = levelLabel
        self.levelProgress = levelProgress
        self.onSelectPractice = onSelectPractice
        self.onSelectBlockTest = onSelectBlockTest
        self.onSelectModuleExam = onSelectModuleExam
        self.onHeartsEmpty = onHeartsEmpty
        _cachedUnits = State(initialValue: LessonPathBuilder.units(for: course))
        _cachedStops = State(initialValue: Self.makePathStops(courseId: course.id))
    }

    private var units: [LessonUnit] { cachedUnits }

    var body: some View {
        VStack(spacing: 0) {
            pathBanner
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(Array(pathStops.enumerated()), id: \.element.id) { index, stop in
                                pathRow(stop, isLast: index == pathStops.count - 1)
                                    .id(stop.id)
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 8)
                        .padding(.bottom, 18)
                    }
                    .onAppear {
                        claimReachedPrizes()
                        scrollToCurrent(proxy)
                    }
                    .onChange(of: refreshCue) { _, _ in
                        claimReachedPrizes()
                        scrollToCurrent(proxy)
                    }
                }
                continueButton
            }
            .background(OwlGlassSheet())
        }
        .background(Color.clear)
        .fullScreenCover(isPresented: $jewelBoxOpening) {
            JewelBoxOpenOverlay(rewardText: prizeBurst ?? "", playsCompanionVideo: prizePlaysVideo) {
                jewelBoxOpening = false
                prizeBurst = nil
                prizePlaysVideo = false
            }
        }
    }

    private var pathBanner: some View {
        ZStack(alignment: .bottom) {
            Color.clear
            VStack(spacing: 8) {
                Spacer().frame(height: 58)
                Text(bannerTitle)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(GameTheme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                Text(bannerDetail)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(GameTheme.ink.opacity(0.78))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                Spacer().frame(height: 36)
            }
            HomeWave()
                .fill(Color.white.opacity(0.18))
                .frame(height: 42)
        }
        .frame(height: 228)
    }

    private var bannerTitle: String {
        if let stop = pathStops.first(where: { $0.id == currentStopId }) {
            return stop.title
        }
        return "\(levelLabel) path complete"
    }

    private var bannerDetail: String {
        course.id == "swedish"
            ? "A0 to C2 · letters, sounds, then real situations."
            : "Alphabets, then Words, then Phrases."
    }

    private var continueButton: some View {
        Button(action: openCurrentStop) {
            Text(currentStopId == nil ? "Path complete" : "Continue")
                .font(.headline.bold())
                .foregroundStyle(GameTheme.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .owlGlassButton(radius: 16, enabled: currentStopId != nil)
        }
        .buttonStyle(.plain)
        .disabled(currentStopId == nil)
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    private var pathStops: [HomePathStop] { cachedStops }

    private static func makePathStops(courseId: String) -> [HomePathStop] {
        var stops: [HomePathStop] = []
        for practice in PracticePathCatalog.practices(for: courseId) {
            stops.append(.practice(practice))
            if let test = SkillTestCatalog.blockTest(containing: practice, courseId: courseId) {
                stops.append(.block(test))
            }
            if let exam = ModuleExamCatalog.exam(after: practice, courseId: courseId) {
                stops.append(.module(exam))
            }
        }
        return stops
    }

    private func pathRow(_ stop: HomePathStop, isLast: Bool) -> some View {
        let completed = stopCompleted(stop)
        let unlocked = stopUnlocked(stop)
        let current = stop.id == currentStopId
        return Button {
            open(stop)
        } label: {
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 0) {
                    ZStack {
                        Circle()
                            .fill(nodeFill(completed: completed, current: current, unlocked: unlocked))
                            .frame(width: current ? 54 : 46, height: current ? 54 : 46)
                        Image(systemName: completed ? "checkmark" : (unlocked ? stop.icon : "lock.fill"))
                            .font(.system(size: current ? 20 : 16, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    if !isLast {
                        Rectangle()
                            .fill(completed ? Color(red: 0.08, green: 0.40, blue: 0.46).opacity(0.45) : Color.white.opacity(0.55))
                            .frame(width: 6, height: 34)
                    }
                }
                .frame(width: 54)

                VStack(alignment: .leading, spacing: 3) {
                    Text(stop.title)
                        .font(.title3.bold())
                        .foregroundStyle(unlocked ? Color(red: 0.12, green: 0.18, blue: 0.20) : Color(red: 0.08, green: 0.22, blue: 0.24).opacity(0.82))
                    Text(stop.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(unlocked ? Color(red: 0.22, green: 0.32, blue: 0.34) : Color(red: 0.08, green: 0.22, blue: 0.24).opacity(0.68))
                    if let marks = stopMarks(stop) {
                        Text("\(marks)/100")
                            .font(.caption.bold())
                            .foregroundStyle(Color(red: 0.12, green: 0.42, blue: 0.36))
                    }
                }
                .padding(.top, 8)
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(.plain)
    }

    private func nodeFill(completed: Bool, current: Bool, unlocked: Bool) -> Color {
        if current { return Color(red: 0.08, green: 0.40, blue: 0.46) }
        if completed { return Color(red: 0.18, green: 0.62, blue: 0.48) }
        if unlocked { return Color(red: 0.22, green: 0.56, blue: 0.74) }
        return Color(red: 0.28, green: 0.40, blue: 0.42)
    }

    private func stopCompleted(_ stop: HomePathStop) -> Bool {
        switch stop {
        case .practice(let practice): return practiceCleared(practice)
        case .block(let test): return gameStore.isBlockTestCleared(courseId: course.id, test: test)
        case .module(let exam): return moduleExamCleared(exam.level)
        }
    }

    private func stopUnlocked(_ stop: HomePathStop) -> Bool {
        switch stop {
        case .practice(let practice): return practiceUnlocked(practice)
        case .block(let test): return blockTestUnlocked(test)
        case .module(let exam): return moduleExamUnlocked(exam)
        }
    }

    private func stopMarks(_ stop: HomePathStop) -> Int? {
        switch stop {
        case .practice(let practice):
            return gameStore.testResult(courseId: course.id, testId: SkillTestCatalog.lessonTestId(for: practice))?.marks
        case .block(let test):
            return gameStore.testResult(courseId: course.id, testId: test.id)?.marks
        case .module(let exam):
            return gameStore.testResult(courseId: course.id, testId: exam.id)?.marks
        }
    }

    private func open(_ stop: HomePathStop) {
        guard stopUnlocked(stop) else { return }
        if !stopCompleted(stop) && !gameStore.canAffordQuestion {
            onHeartsEmpty()
            return
        }
        switch stop {
        case .practice(let practice):
            guard let unit = units.first(where: { $0.weekNumber == practice.weekNumber }) else { return }
            onSelectPractice(unit)
        case .block(let test):
            onSelectBlockTest(test)
        case .module(let exam):
            onSelectModuleExam(exam)
        }
    }

    private func openCurrentStop() {
        guard let stop = pathStops.first(where: { $0.id == currentStopId }) else { return }
        open(stop)
    }

    private func levelSection(_ group: PracticeLevelGroup) -> some View {
        let cleared = group.practices.filter { practiceCleared($0) }.count
        let complete = cleared == group.practices.count && moduleExamCleared(group.level)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(group.title)
                        .font(.title3.bold())
                        .foregroundStyle(Color(red: 0.10, green: 0.22, blue: 0.24))
                    Text(complete ? "\(group.level) complete" : "\(cleared)/\(group.practices.count) practices")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(complete ? Color(red: 0.16, green: 0.55, blue: 0.38) : Color(red: 0.32, green: 0.42, blue: 0.44))
                }
                Spacer()
                if complete {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Color(red: 0.16, green: 0.62, blue: 0.42))
                }
            }
            .padding(.horizontal, 4)

            VStack(spacing: 8) {
                ForEach(group.practices) { practice in
                    practiceRow(practice)
                        .id(practice.id)
                    if let test = SkillTestCatalog.blockTest(containing: practice, courseId: course.id) {
                        blockTestRow(test)
                            .id(test.id)
                    }
                    if let exam = ModuleExamCatalog.exam(after: practice, courseId: course.id) {
                        moduleExamRow(exam)
                            .id(exam.id)
                    }
                }
            }

            if complete && moduleExamCleared(group.level) {
                Text("\(group.level) module test is done. The next level is open.")
                    .font(.caption)
                    .foregroundStyle(Color(red: 0.22, green: 0.40, blue: 0.38))
                    .padding(.horizontal, 4)
            } else if complete {
                Text("\(group.level) practices are done. Take the module test to open the next level.")
                    .font(.caption)
                    .foregroundStyle(Color(red: 0.22, green: 0.40, blue: 0.38))
                    .padding(.horizontal, 4)
            }
        }
        .padding(12)
        .owlGlassCard(radius: 20)
    }

    private func practiceRow(_ practice: PracticeItem) -> some View {
        let unit = units.first { $0.weekNumber == practice.weekNumber }
        let completed = practiceCleared(practice)
        let unlocked = practiceUnlocked(practice)
        let current = practice.id == currentPracticeId
        return Button {
            guard let unit, unlocked else { return }
            if !completed && !gameStore.canAffordQuestion {
                onHeartsEmpty()
                return
            }
            onSelectPractice(unit)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(rowFill(completed: completed, current: current, unlocked: unlocked))
                        .frame(width: 44, height: 44)
                    Image(systemName: completed ? "checkmark" : (unlocked ? practice.icon : "lock.fill"))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(practice.title)
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.10, green: 0.20, blue: 0.22))
                    Text(practice.subtitle)
                        .font(.caption)
                        .foregroundStyle(Color(red: 0.34, green: 0.42, blue: 0.44))
                }
                Spacer()
                if current {
                    Text("NOW")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(red: 0.98, green: 0.58, blue: 0.12))
                        .clipShape(Capsule())
                } else if completed {
                    VStack(alignment: .trailing, spacing: 3) {
                        if let marks = gameStore.testResult(courseId: course.id, testId: SkillTestCatalog.lessonTestId(for: practice))?.marks {
                            Text("\(marks)/100")
                                .font(.caption.bold())
                                .foregroundStyle(Color(red: 0.12, green: 0.42, blue: 0.36))
                        }
                        let stars = unit.map { gameStore.unitStars(courseId: course.id, nodeIds: $0.nodes.map(\.id)) } ?? 0
                        HStack(spacing: 1) {
                            ForEach(0..<3, id: \.self) { star in
                                Image(systemName: star < stars ? "star.fill" : "star")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(star < stars ? Color(red: 0.98, green: 0.76, blue: 0.16) : Color(red: 0.78, green: 0.80, blue: 0.80))
                            }
                        }
                    }
                }
            }
            .padding(10)
            .background(current ? Color(red: 1.0, green: 0.96, blue: 0.88) : Color(red: 0.96, green: 0.97, blue: 0.96))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(current ? Color(red: 0.98, green: 0.72, blue: 0.22) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .opacity(unlocked ? 1 : 0.62)
    }

    private func blockTestRow(_ test: BlockSkillTest) -> some View {
        let completed = gameStore.isBlockTestCleared(courseId: course.id, test: test)
        let unlocked = blockTestUnlocked(test)
        let current = test.id == currentStopId
        return Button {
            guard unlocked else { return }
            if !completed && !gameStore.canAffordQuestion {
                onHeartsEmpty()
                return
            }
            onSelectBlockTest(test)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(rowFill(completed: completed, current: current, unlocked: unlocked))
                        .frame(width: 44, height: 44)
                    Image(systemName: completed ? "checkmark" : (unlocked ? "checkmark.seal.fill" : "lock.fill"))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(test.title)
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.10, green: 0.20, blue: 0.22))
                    Text(test.subtitle)
                        .font(.caption)
                        .foregroundStyle(Color(red: 0.34, green: 0.42, blue: 0.44))
                }
                Spacer()
                if current {
                    Text("NOW")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(red: 0.98, green: 0.58, blue: 0.12))
                        .clipShape(Capsule())
                } else if let marks = gameStore.testResult(courseId: course.id, testId: test.id)?.marks {
                    Text("\(marks)/100")
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.12, green: 0.42, blue: 0.36))
                }
            }
            .padding(10)
            .background(current ? Color(red: 1.0, green: 0.96, blue: 0.88) : Color(red: 0.93, green: 0.95, blue: 0.98))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(current ? Color(red: 0.98, green: 0.72, blue: 0.22) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .opacity(unlocked ? 1 : 0.62)
    }

    private func moduleExamRow(_ exam: ModuleExam) -> some View {
        let completed = moduleExamCleared(exam.level)
        let unlocked = moduleExamUnlocked(exam)
        let current = exam.id == currentStopId
        return Button {
            guard unlocked else { return }
            if !completed && !gameStore.canAffordQuestion {
                onHeartsEmpty()
                return
            }
            onSelectModuleExam(exam)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(rowFill(completed: completed, current: current, unlocked: unlocked))
                        .frame(width: 44, height: 44)
                    Image(systemName: completed ? "checkmark" : (unlocked ? "doc.text.fill" : "lock.fill"))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(exam.title)
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.10, green: 0.20, blue: 0.22))
                    Text(ModuleExamCatalog.examName(for: exam.level, courseId: course.id))
                        .font(.caption)
                        .foregroundStyle(Color(red: 0.34, green: 0.42, blue: 0.44))
                }
                Spacer()
                if current {
                    Text("NOW")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(red: 0.98, green: 0.58, blue: 0.12))
                        .clipShape(Capsule())
                } else if let marks = gameStore.testResult(courseId: course.id, testId: exam.id)?.marks {
                    Text("\(marks)/100")
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.12, green: 0.42, blue: 0.36))
                }
            }
            .padding(10)
            .background(current ? Color(red: 1.0, green: 0.96, blue: 0.88) : Color(red: 0.94, green: 0.93, blue: 0.98))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(current ? Color(red: 0.98, green: 0.72, blue: 0.22) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .opacity(unlocked ? 1 : 0.62)
    }

    private var currentStopId: String? {
        if let test = SkillTestCatalog.blockTests(for: course.id).first(where: { blockTestUnlocked($0) && !gameStore.isBlockTestCleared(courseId: course.id, test: $0) }) {
            return test.id
        }
        if let exam = ModuleExamCatalog.exams(for: course.id).first(where: { moduleExamUnlocked($0) && !moduleExamCleared($0.level) }) {
            return exam.id
        }
        return PracticePathCatalog.practices(for: course.id).first { !practiceCleared($0) }?.id
    }

    private var currentPracticeId: String? { currentStopId }

    private func practiceCleared(_ practice: PracticeItem) -> Bool {
        guard let unit = units.first(where: { $0.weekNumber == practice.weekNumber }) else { return false }
        return gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
    }

    private func practiceUnlocked(_ practice: PracticeItem) -> Bool {
        guard let index = PracticePathCatalog.practices(for: course.id).firstIndex(where: { $0.id == practice.id }) else { return false }
        if practiceCleared(practice) { return true }
        let priorPracticesClear = PracticePathCatalog.practices(for: course.id).prefix(index).allSatisfy { practiceCleared($0) }
        let priorTestsClear = SkillTestCatalog.blockTests(for: course.id)
            .filter { $0.afterLessonCount <= index }
            .allSatisfy { gameStore.isBlockTestCleared(courseId: course.id, test: $0) }
        let priorModulesClear = ModuleExamCatalog.exams(for: course.id)
            .filter { exam in
                guard let last = exam.practices.last,
                      let lastIndex = PracticePathCatalog.practices(for: course.id).firstIndex(where: { $0.id == last.id }) else { return false }
                return lastIndex < index
            }
            .allSatisfy { moduleExamCleared($0.level) }
        return priorPracticesClear && priorTestsClear && priorModulesClear
    }

    private func moduleExamCleared(_ level: String) -> Bool {
        guard let exam = ModuleExamCatalog.exam(for: level, courseId: course.id) else { return false }
        guard gameStore.isLessonCompleted(courseId: course.id, nodeId: exam.nodeId) else { return false }
        if let marks = gameStore.testResult(courseId: course.id, testId: exam.id)?.marks {
            return marks >= ModuleExamCatalog.passMark
        }
        return true
    }

    private func moduleExamUnlocked(_ exam: ModuleExam) -> Bool {
        if moduleExamCleared(exam.level) { return true }
        let practicesClear = exam.practices.allSatisfy { practiceCleared($0) }
        guard let last = exam.practices.last,
              let lastIndex = PracticePathCatalog.practices(for: course.id).firstIndex(where: { $0.id == last.id }) else { return false }
        let testsClear = SkillTestCatalog.blockTests(for: course.id)
            .filter { $0.afterLessonCount <= lastIndex + 1 }
            .allSatisfy { gameStore.isBlockTestCleared(courseId: course.id, test: $0) }
        return practicesClear && testsClear
    }

    private func blockTestUnlocked(_ test: BlockSkillTest) -> Bool {
        if gameStore.isBlockTestCleared(courseId: course.id, test: test) { return true }
        return PracticePathCatalog.practices(for: course.id).prefix(test.afterLessonCount).allSatisfy { practiceCleared($0) }
    }

    private func rowFill(completed: Bool, current: Bool, unlocked: Bool) -> Color {
        if completed { return Color(red: 0.18, green: 0.68, blue: 0.36) }
        if current { return Color(red: 0.98, green: 0.58, blue: 0.12) }
        if unlocked { return Color(red: 0.22, green: 0.56, blue: 0.74) }
        return Color(red: 0.55, green: 0.60, blue: 0.62)
    }

    private func scrollToCurrent(_ proxy: ScrollViewProxy) {
        guard let currentStopId else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.35)) {
                proxy.scrollTo(currentStopId, anchor: .center)
            }
        }
    }

    private func claimReachedPrizes() {
        for prize in PathPrizeCatalog.prizes(for: course) {
            guard gameStore.isLessonCompleted(courseId: course.id, nodeId: prize.afterNodeId) else { continue }
            let gained = gameStore.claimPrize(prize.id, reward: prize.reward)
            if gained > 0 {
                prizeBurst = "+\(gained) gems"
                prizePlaysVideo = prize.playsCompanionVideo
                jewelBoxOpening = true
            }
        }
    }
}

private enum HomePathStop: Identifiable {
    case practice(PracticeItem)
    case block(BlockSkillTest)
    case module(ModuleExam)

    var id: String {
        switch self {
        case .practice(let practice): return practice.id
        case .block(let test): return test.id
        case .module(let exam): return exam.id
        }
    }

    var title: String {
        switch self {
        case .practice(let practice): return practice.title
        case .block(let test): return test.title
        case .module(let exam): return exam.title
        }
    }

    var subtitle: String {
        switch self {
        case .practice(let practice): return practice.subtitle
        case .block(let test): return test.subtitle
        case .module(let exam): return exam.subtitle
        }
    }

    var icon: String {
        switch self {
        case .practice(let practice): return practice.icon
        case .block: return "checkmark.seal.fill"
        case .module: return "doc.text.fill"
        }
    }
}

private struct HomeWave: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.45))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.28, y: rect.height * 0.18),
            control1: CGPoint(x: rect.width * 0.08, y: rect.height * 0.05),
            control2: CGPoint(x: rect.width * 0.18, y: rect.height * 0.02)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 0.62, y: rect.height * 0.42),
            control1: CGPoint(x: rect.width * 0.40, y: rect.height * 0.38),
            control2: CGPoint(x: rect.width * 0.50, y: rect.height * 0.62)
        )
        path.addCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.22),
            control1: CGPoint(x: rect.width * 0.76, y: rect.height * 0.18),
            control2: CGPoint(x: rect.width * 0.88, y: rect.height * 0.02)
        )
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}
