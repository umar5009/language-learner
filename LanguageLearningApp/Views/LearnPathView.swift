import SwiftUI

struct LearnPathView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore

    @State private var activeNode: LessonNode?
    @State private var showLivesAlert = false
    @State private var showStreak = false
    @State private var walkCue = 0

    private var orderedIds: [String] { LessonPathBuilder.orderedNodeIds(for: course) }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.47, green: 0.78, blue: 0.94).ignoresSafeArea()
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 0) {
                            header
                            PathMapView(
                                course: course,
                                walkCue: walkCue,
                                onSelect: { activeNode = $0 },
                                onHeartsEmpty: { showLivesAlert = true }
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
            .alert(profile.text(.heartsEmpty), isPresented: $showLivesAlert) {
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
                        .foregroundStyle(Color(red: 0.10, green: 0.22, blue: 0.20))
                    Text(profile.text(.gamePathSubtitle))
                        .font(.caption)
                        .foregroundStyle(Color(red: 0.16, green: 0.30, blue: 0.28).opacity(0.8))
                }
                Spacer()
            }
            HStack(spacing: 8) {
                Button { showStreak = true } label: {
                    GameStatChip(image: "StreakFlame", value: "\(gameStore.streak)", tint: .orange)
                }
                .buttonStyle(.plain)
                GameStatChip(icon: "bolt.fill", value: "\(gameStore.xp)", tint: GameTheme.gold)
                GemLifeChip(
                    imageName: PathPrizeCatalog.nextPrize(for: course, claimed: gameStore.claimedPrizes)?.imageName ?? "PrizeGemRuby",
                    count: gameStore.gems
                )
                .background(Color.white.opacity(0.2))
                .clipShape(Capsule())
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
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
