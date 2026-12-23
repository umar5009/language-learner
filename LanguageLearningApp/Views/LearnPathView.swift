import SwiftUI

struct LearnPathView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var activeNode: LessonNode?
    @State private var showHeartsAlert = false
    @State private var showStreak = false
    @State private var walkCue = 0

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
                            PathMapView(
                                course: course,
                                walkCue: walkCue,
                                onSelect: { activeNode = $0 },
                                onHeartsEmpty: { showHeartsAlert = true }
                            )
                            examFooter
                        }
                        .padding(.bottom, 88)
                    }
                    .onAppear {
                        scrollToCurrent(proxy)
                    }
                    .onChange(of: activeNode == nil) { _, dismissed in
                        if dismissed {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                scrollToCurrent(proxy)
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(item: $activeNode, onDismiss: {
                walkCue += 1
            }) { node in
                if let week = LessonPathBuilder.week(for: node, in: course) {
                    LessonSessionView(course: course, week: week, node: node)
                }
            }
            .sheet(isPresented: $showStreak) {
                StreakCalendarView()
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
                Button { showStreak = true } label: {
                    GameStatChip(image: "StreakFlame", value: "\(gameStore.streak)", tint: .orange)
                }
                .buttonStyle(.plain)
                GameStatChip(icon: "bolt.fill", value: "\(gameStore.xp)", tint: GameTheme.gold)
                GameStatChip(image: "LifeHeart", value: "\(gameStore.hearts)", tint: GameTheme.heart)
                GameStatChip(icon: "diamond.fill", value: "\(gameStore.gems)", tint: GameTheme.gem)
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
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

    private func scrollToCurrent(_ proxy: ScrollViewProxy) {
        if let current = gameStore.currentNodeId(courseId: course.id, orderedIds: orderedIds) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation { proxy.scrollTo(current, anchor: .center) }
            }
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
