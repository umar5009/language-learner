import SwiftUI

struct LearnPathView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var activeNode: LessonNode?
    @State private var showLivesAlert = false
    @State private var showStreak = false
    @State private var walkCue = 0
    @State private var progressFill = 0.0

    private var orderedIds: [String] { LessonPathBuilder.orderedNodeIds(for: course) }
    private var completedLessons: Int {
        orderedIds.filter { gameStore.isLessonCompleted(courseId: course.id, nodeId: $0) }.count
    }
    private var progressPercent: Int {
        guard !orderedIds.isEmpty else { return 0 }
        return Int((Double(completedLessons) / Double(orderedIds.count) * 100).rounded())
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color(red: 0.55, green: 0.78, blue: 0.90).ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    CountryMapView(
                        course: course,
                        walkCue: walkCue,
                        onSelectUnit: { openStage($0) },
                        onHeartsEmpty: { showLivesAlert = true }
                    )
                    .padding(.bottom, 86)
                }
                progressCard
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }
            .navigationBarHidden(true)
            .fullScreenCover(item: $activeNode, onDismiss: {
                walkCue += 1
            }) { node in
                if let week = LessonPathBuilder.week(for: node, in: course) {
                    LessonSessionView(
                        course: course,
                        week: week,
                        node: node,
                        cityNodeIds: LessonPathBuilder.units(for: course)
                            .first(where: { $0.nodes.contains(where: { $0.id == node.id }) })?
                            .nodes.map(\.id) ?? [node.id]
                    )
                }
            }
            .sheet(isPresented: $showStreak) {
                StreakCalendarView()
            }
            .alert(profile.text(.heartsEmpty), isPresented: $showLivesAlert) {
                Button(profile.text(.done), role: .cancel) {}
            } message: {
                Text(profile.text(.heartsEmptyHint))
            }
            .onAppear {
                gameStore.reconcileCityStages(
                    courseId: course.id,
                    units: LessonPathBuilder.units(for: course).map { ($0.id, $0.nodes.map(\.id)) }
                )
                progressFill = 0
                withAnimation(.easeInOut(duration: 1.1).delay(0.25)) {
                    progressFill = Double(progressPercent) / 100
                }
                if profile.launchFirstLesson {
                    profile.launchFirstLesson = false
                    if let unit = LessonPathBuilder.units(for: course).first(where: { unit in
                        !gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
                    }) {
                        openStage(unit)
                    }
                }
            }
            .onChange(of: walkCue) { _, _ in
                withAnimation(.easeInOut(duration: 0.8)) {
                    progressFill = Double(progressPercent) / 100
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private var header: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(Color(red: 0.18, green: 0.62, blue: 0.48))
                Text("LinguaPath")
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.28, blue: 0.30))
                    .lineLimit(1)
                    .fixedSize()
            }
            Spacer()
            Button { showStreak = true } label: {
                VStack(spacing: 1) {
                    HStack(spacing: 4) {
                        Image("StreakFlame")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
                        Text("\(gameStore.streak)")
                            .font(.headline.bold())
                    }
                    Text("DAY STREAK")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(Color(red: 0.18, green: 0.28, blue: 0.28))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.92))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            VStack(spacing: 1) {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(GameTheme.gold)
                    Text("\(gameStore.xp)")
                        .font(.headline.bold())
                }
                Text("XP")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .foregroundStyle(Color(red: 0.18, green: 0.28, blue: 0.28))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.92))
            .clipShape(Capsule())
            GemLifeChip(
                imageName: PathPrizeCatalog.nextPrize(for: course, claimed: gameStore.claimedPrizes)?.imageName ?? "PrizeGemRuby",
                count: gameStore.gems
            )
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Color.white.opacity(0.94))
    }

    private var progressCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Color(red: 0.82, green: 0.88, blue: 0.86), lineWidth: 7)
                Circle()
                    .trim(from: 0, to: progressFill)
                    .stroke(Color(red: 0.12, green: 0.58, blue: 0.56), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(progressPercent)%")
                    .font(.caption.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.28, blue: 0.30))
            }
            .frame(width: 58, height: 58)

            VStack(alignment: .leading, spacing: 6) {
                Text("Your progress in \(course.name)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.20, blue: 0.22))
                Text(progressPercent >= 100 ? "Course complete" : "You're on a good path")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(red: 0.86, green: 0.90, blue: 0.88))
                        Capsule()
                            .fill(Color(red: 0.12, green: 0.58, blue: 0.56))
                            .frame(width: max(8, geo.size.width * progressFill))
                    }
                }
                .frame(height: 7)
            }

            VStack(spacing: 2) {
                Image(systemName: "trophy.fill")
                    .foregroundStyle(GameTheme.gold)
                Text("\(completedLessons)")
                    .font(.headline.bold())
                Text("LESSONS")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 64)
        }
        .padding(12)
        .background(Color.white.opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
    }

    private func openStage(_ unit: LessonUnit) {
        let cleared = gameStore.isUnitCleared(courseId: course.id, nodeIds: unit.nodes.map(\.id))
        let next = stageNode(for: unit)
        if !cleared && !gameStore.canAffordQuestion {
            showLivesAlert = true
            return
        }
        activeNode = next
    }

    private func stageNode(for unit: LessonUnit) -> LessonNode {
        if unit.index <= 1 {
            return unit.nodes.first ?? unit.nodes[0]
        }
        return unit.nodes.first(where: { $0.kind == .review }) ?? unit.nodes[0]
    }
}
