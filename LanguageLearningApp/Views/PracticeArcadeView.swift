import SwiftUI

struct PracticeArcadeView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var progressStore: ProgressStore
    @EnvironmentObject var gameStore: GameStore

    @State private var session: PracticeLaunch?
    @State private var chestOpen = false
    @State private var chestBounce = false
    @State private var jewelBoxOpening = false
    @State private var jewelRewardText = ""

    private var practicedWeeks: [CourseWeek] {
        course.weeks.filter { week in
            progressStore.weekAverage(languageId: course.id, week: week.week) != nil
                || gameStore.completedCount(courseId: course.id, nodeIds: LessonPathBuilder.units(for: course).first { $0.weekNumber == week.week }?.nodes.map(\.id) ?? []) > 0
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                GameTheme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(profile.text(.practiceArcade))
                            .font(.largeTitle.bold())
                            .foregroundStyle(GameTheme.text)
                        Text(profile.text(.practiceArcadeHint))
                            .foregroundStyle(GameTheme.muted)

                        questCard

                        practiceTile(
                            title: profile.text(.quickPractice),
                            subtitle: profile.text(.quickPracticeHint),
                            icon: "bolt.fill",
                            tint: GameTheme.gold
                        ) {
                            let drills = LessonPathBuilder.practiceMix(course: course, completedWeeks: practicedWeeks)
                            if let week = practicedWeeks.last ?? course.weeks.first {
                                session = PracticeLaunch(week: week, drills: drills)
                            }
                        }

                        practiceTile(
                            title: profile.text(.speakDrill),
                            subtitle: profile.text(.speakDrillHint),
                            icon: "mic.fill",
                            tint: GameTheme.path
                        ) {
                            let week = practicedWeeks.last ?? course.weeks[0]
                            let node = LessonPathBuilder.units(for: course).first { $0.weekNumber == week.week }?.nodes.first { $0.kind == .listenSpeak }
                            if let node {
                                session = PracticeLaunch(week: week, drills: LessonPathBuilder.drills(for: node, week: week, course: course), node: node)
                            }
                        }

                        practiceTile(
                            title: profile.text(.compareDrill),
                            subtitle: profile.text(.compareDrillHint),
                            icon: "rectangle.split.2x1.fill",
                            tint: GameTheme.gem
                        ) {
                            let week = practicedWeeks.last ?? course.weeks[0]
                            let node = LessonPathBuilder.units(for: course).first { $0.weekNumber == week.week }?.nodes.first { $0.kind == .grammar }
                            if let node {
                                let drills = LessonPathBuilder.drills(for: node, week: week, course: course).filter { $0.kind == .compare || $0.kind == .fillBlank || $0.kind == .selectMeaning }
                                session = PracticeLaunch(week: week, drills: drills.isEmpty ? LessonPathBuilder.drills(for: node, week: week, course: course) : drills, node: node)
                            }
                        }

                        if !GameStore.unlimitedGems && gameStore.gems < GameStore.startingGems {
                            GamePrimaryButton(title: profile.text(.practiceRefill), fill: GameTheme.gem) {
                                let drills = LessonPathBuilder.practiceMix(course: course, completedWeeks: practicedWeeks)
                                if let week = course.weeks.first {
                                    session = PracticeLaunch(week: week, drills: Array(drills.prefix(6)), refill: true)
                                }
                            }
                        }
                    }
                    .padding(20)
                }

            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $jewelBoxOpening) {
                JewelBoxOpenOverlay(rewardText: jewelRewardText) {
                    jewelBoxOpening = false
                }
            }
            .fullScreenCover(item: $session) { launch in
                LessonSessionView(
                    course: course,
                    week: launch.week,
                    node: launch.node ?? LessonNode(id: "practice", unitIndex: 0, weekNumber: launch.week.week, kind: .review, title: "Practice", subtitle: ""),
                    customDrills: launch.drills,
                    awardsLessonCredit: false
                )
            }
        }
    }

    private var questCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                RewardChestIcon(open: chestOpen || gameStore.questClaimed, glow: gameStore.dailyQuestComplete && !gameStore.questClaimed)
                    .scaleEffect(0.62)
                    .frame(width: 118, height: 112)
                    .scaleEffect(chestBounce ? 1.08 : 1)
                    .rotationEffect(.degrees(chestBounce ? 3 : -2))
                    .onTapGesture { claimChest() }
                VStack(alignment: .leading, spacing: 6) {
                    Text(profile.text(.dailyQuest))
                        .font(.caption.bold())
                        .foregroundStyle(GameTheme.muted)
                    Text(profile.text(.dailyQuestBody))
                        .font(.headline)
                        .foregroundStyle(GameTheme.text)
                    ProgressView(value: gameStore.dailyQuestProgress)
                        .tint(GameTheme.gold)
                }
            }
            HStack {
                questFlag(profile.text(.questLesson), done: gameStore.dailyLessonDone)
                questFlag(profile.text(.questSpeak), done: gameStore.dailySpeakCount >= 2)
                questFlag(profile.text(.questTalk), done: gameStore.dailyTalkDone)
            }
            if gameStore.dailyQuestComplete && !gameStore.questClaimed {
                GamePrimaryButton(title: "OPEN CHEST", fill: GameTheme.gold) {
                    claimChest()
                }
            } else if gameStore.questClaimed {
                Text(chestOpen ? "+8 gems · +20 XP" : profile.text(.completed))
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.path)
            }
        }
        .padding()
        .background(GameTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onAppear {
            guard gameStore.dailyQuestComplete && !gameStore.questClaimed else { return }
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                chestBounce = true
            }
        }
    }

    private func claimChest() {
        guard gameStore.dailyQuestComplete, !gameStore.questClaimed else { return }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            chestOpen = true
        }
        _ = gameStore.claimDailyQuest()
        jewelRewardText = "+8 gems"
        jewelBoxOpening = true
    }

    private func questFlag(_ title: String, done: Bool) -> some View {
        Label(title, systemImage: done ? "checkmark.circle.fill" : "circle")
            .font(.caption2)
            .foregroundStyle(done ? GameTheme.path : GameTheme.muted)
            .frame(maxWidth: .infinity)
    }

    private func practiceTile(title: String, subtitle: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(tint)
                    .frame(width: 44, height: 44)
                    .background(tint.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline).foregroundStyle(GameTheme.text)
                    Text(subtitle).font(.caption).foregroundStyle(GameTheme.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(GameTheme.muted)
            }
            .padding()
            .background(GameTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

private struct PracticeLaunch: Identifiable {
    let id = UUID()
    let week: CourseWeek
    let drills: [DrillItem]
    var node: LessonNode? = nil
    var refill: Bool = false
}
