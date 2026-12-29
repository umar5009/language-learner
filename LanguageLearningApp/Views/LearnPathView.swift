import SwiftUI

struct LearnPathView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var activeUnit: LessonUnit?
    @State private var activeBlockTest: BlockSkillTest?
    @State private var activeModuleExam: ModuleExam?
    @State private var showLivesAlert = false
    @State private var showStreak = false
    @State private var showLeaderboard = false
    @State private var walkCue = 0
    @State private var progressFill = 0.0
    @State private var cachedUnits: [LessonUnit]

    init(course: LanguageCourse) {
        self.course = course
        _cachedUnits = State(initialValue: LessonPathBuilder.units(for: course))
    }

    private var units: [LessonUnit] { cachedUnits }
    private var activeLevel: String {
        PracticePathCatalog.groups(for: course.id).first { !levelReached($0.level) }?.level
            ?? CourseStartCatalog.displayName(for: profile.startLevel)
    }
    private var levelProgressPercent: Int {
        let practices = PracticePathCatalog.practices(for: course.id).filter { $0.level == activeLevel }
        guard !practices.isEmpty else { return 0 }
        let cleared = practices.filter { practice in
            guard let unit = units.first(where: { $0.weekNumber == practice.weekNumber }) else { return false }
            return gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        }.count
        let examDone = ModuleExamCatalog.exam(for: activeLevel).map { moduleExamPassed($0) } ?? false
        let done = cleared + (examDone ? 1 : 0)
        let total = practices.count + 1
        return Int((Double(done) / Double(total) * 100).rounded())
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                OwlCanvasBackground()
                PracticePathView(
                    course: course,
                    refreshCue: walkCue,
                    levelLabel: activeLevel,
                    levelProgress: progressFill,
                    onSelectPractice: { openStage($0) },
                    onSelectBlockTest: { openBlockTest($0) },
                    onSelectModuleExam: { openModuleExam($0) },
                    onHeartsEmpty: { showLivesAlert = true }
                )
                header
            }
            .navigationBarHidden(true)
            .fullScreenCover(item: $activeUnit, onDismiss: {
                walkCue += 1
            }) { unit in
                if let week = course.weeks.first(where: { $0.week == unit.weekNumber }) {
                    let node = LessonPathBuilder.cityNode(for: unit, cityName: unit.title)
                    LessonSessionView(
                        course: course,
                        week: week,
                        node: node,
                        customDrills: LessonPathBuilder.cityDrills(
                            week: week,
                            course: course,
                            unitIndex: unit.index,
                            node: node
                        ),
                        cityNodeIds: unit.nodes.map(\.id),
                        lessonTestDrills: LessonPathBuilder.lessonTestDrills(
                            week: week,
                            course: course,
                            unitIndex: unit.index,
                            node: node
                        ),
                        testRecordId: PracticePathCatalog.practice(forWeek: week.week, courseId: course.id).map { SkillTestCatalog.lessonTestId(for: $0) }
                    )
                }
            }
            .fullScreenCover(item: $activeBlockTest, onDismiss: {
                walkCue += 1
            }) { test in
                if let practice = test.practices.last,
                   let week = course.weeks.first(where: { $0.week == practice.weekNumber }) {
                    LessonSessionView(
                        course: course,
                        week: week,
                        node: LessonNode(
                            id: test.nodeId,
                            unitIndex: test.afterLessonCount,
                            weekNumber: week.week,
                            kind: .checkpoint,
                            title: test.title,
                            subtitle: test.subtitle
                        ),
                        customDrills: LessonPathBuilder.blockTestDrills(course: course, test: test),
                        testRecordId: test.id,
                        isSkillTest: true,
                        celebrationTitle: "Test Complete!"
                    )
                }
            }
            .fullScreenCover(item: $activeModuleExam, onDismiss: {
                walkCue += 1
            }) { exam in
                if let practice = exam.practices.last,
                   let week = course.weeks.first(where: { $0.week == practice.weekNumber }) {
                    LessonSessionView(
                        course: course,
                        week: week,
                        node: LessonNode(
                            id: exam.nodeId,
                            unitIndex: PracticePathCatalog.practices(for: course.id).count,
                            weekNumber: week.week,
                            kind: .checkpoint,
                            title: exam.title,
                            subtitle: ModuleExamCatalog.examName(for: exam.level, courseId: course.id)
                        ),
                        customDrills: ModuleExamCatalog.drills(for: course, exam: exam),
                        testRecordId: exam.id,
                        isSkillTest: true,
                        celebrationTitle: "Module Test Complete!",
                        testIntroTitle: exam.title,
                        testIntroDetail: "\(ModuleExamCatalog.examName(for: exam.level, courseId: course.id)). Four papers: listening, reading, writing, and speaking. Pass mark \(ModuleExamCatalog.passMark)/100."
                    )
                }
            }
            .fullScreenCover(isPresented: $showStreak) {
                StreakCalendarView()
            }
            .fullScreenCover(isPresented: $showLeaderboard) {
                LeaderboardView(course: course)
            }
            .alert(profile.text(.heartsEmpty), isPresented: $showLivesAlert) {
                Button(profile.text(.done), role: .cancel) {}
            } message: {
                Text(profile.text(.heartsEmptyHint))
            }
            .onAppear {
                progressFill = 0
                withAnimation(.easeInOut(duration: 1.1).delay(0.25)) {
                    progressFill = Double(levelProgressPercent) / 100
                }
                if profile.launchFirstLesson {
                    profile.launchFirstLesson = false
                    if let test = SkillTestCatalog.blockTests(for: course.id).first(where: { test in
                        PracticePathCatalog.practices(for: course.id).prefix(test.afterLessonCount).allSatisfy { practice in
                            guard let unit = units.first(where: { $0.weekNumber == practice.weekNumber }) else { return false }
                            return gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
                        } && !gameStore.isBlockTestCleared(courseId: course.id, test: test)
                    }) {
                        openBlockTest(test)
                    } else if let exam = ModuleExamCatalog.exams(for: course.id).first(where: { exam in
                        exam.practices.allSatisfy { practice in
                            guard let unit = units.first(where: { $0.weekNumber == practice.weekNumber }) else { return false }
                            return gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
                        } && !moduleExamPassed(exam)
                    }) {
                        openModuleExam(exam)
                    } else if let unit = LessonPathBuilder.units(for: course).first(where: { unit in
                        !gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
                    }) {
                        openStage(unit)
                    }
                }
            }
            .onChange(of: walkCue) { _, _ in
                withAnimation(.easeInOut(duration: 0.8)) {
                    progressFill = Double(levelProgressPercent) / 100
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(spacing: 10) {
            levelProgressCircle
            Spacer()
            Button { showStreak = true } label: {
                HStack(spacing: 4) {
                    Image("StreakFlame")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                    Text("\(gameStore.streak)")
                        .font(.headline.bold())
                }
                .foregroundStyle(GameTheme.ink)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .background(Color.white.opacity(0.28))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(GameTheme.gold)
                Text("\(gameStore.xp)")
                    .font(.headline.bold())
            }
            .foregroundStyle(GameTheme.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .background(Color.white.opacity(0.28))
            .clipShape(Capsule())
            Button { showLeaderboard = true } label: {
                Image(systemName: "trophy.fill")
                    .foregroundStyle(GameTheme.gold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                .background(Color.white.opacity(0.28))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Leaderboard")
            GemLifeChip(count: gameStore.gems)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    private var levelProgressCircle: some View {
        ZStack {
            Circle()
                .stroke(GameTheme.ink.opacity(0.18), lineWidth: 4)
            Circle()
                .trim(from: 0, to: progressFill)
                .stroke(Color(red: 0.08, green: 0.40, blue: 0.46), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(activeLevel)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(GameTheme.ink)
        }
        .frame(width: 42, height: 42)
        .accessibilityLabel("\(activeLevel) progress \(levelProgressPercent) percent")
    }

    private func levelReached(_ level: String) -> Bool {
        let practices = PracticePathCatalog.practices(for: course.id).filter { $0.level == level }
        let practicesClear = practices.allSatisfy { practice in
            guard let unit = units.first(where: { $0.weekNumber == practice.weekNumber }) else { return false }
            return gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        }
        let examClear = ModuleExamCatalog.exam(for: level, courseId: course.id).map { moduleExamPassed($0) } ?? true
        return !practices.isEmpty && practicesClear && examClear
    }

    private func openStage(_ unit: LessonUnit) {
        let cleared = gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        if !cleared && !gameStore.canAffordQuestion {
            showLivesAlert = true
            return
        }
        activeUnit = unit
    }

    private func openBlockTest(_ test: BlockSkillTest) {
        let cleared = gameStore.isBlockTestCleared(courseId: course.id, test: test)
        if !cleared && !gameStore.canAffordQuestion {
            showLivesAlert = true
            return
        }
        activeBlockTest = test
    }

    private func moduleExamPassed(_ exam: ModuleExam) -> Bool {
        guard gameStore.isLessonCompleted(courseId: course.id, nodeId: exam.nodeId) else { return false }
        if let marks = gameStore.testResult(courseId: course.id, testId: exam.id)?.marks {
            return marks >= ModuleExamCatalog.passMark
        }
        return true
    }

    private func openModuleExam(_ exam: ModuleExam) {
        let cleared = moduleExamPassed(exam)
        if !cleared && !gameStore.canAffordQuestion {
            showLivesAlert = true
            return
        }
        activeModuleExam = exam
    }
}
