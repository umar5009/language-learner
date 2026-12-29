import SwiftUI

struct GameProfileView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore
    @EnvironmentObject var progressStore: ProgressStore

    @State private var showSettings = false
    @State private var showStreak = false
    @State private var showAvatar = false
    @State private var showLeaderboard = false

    var body: some View {
        NavigationStack {
            ZStack {
                OwlCanvasBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(profile.text(.youTab))
                            .font(.largeTitle.bold())
                            .foregroundStyle(GameTheme.ink)

                        HStack(spacing: 10) {
                            Button { showStreak = true } label: {
                                statBox(profile.text(.streak), "\(gameStore.streak)", image: "StreakFlame", tint: .orange)
                            }
                            .buttonStyle(.plain)
                            statBox("XP", "\(gameStore.xp)", icon: "bolt.fill", tint: GameTheme.gold)
                            statBox("Gem lives", gameStore.gemDisplay, image: "GemIcon", tint: GameTheme.gem)
                        }

                        Button { showAvatar = true } label: {
                            HStack(spacing: 14) {
                                LearnerAvatarView(
                                    skinIndex: profile.avatarSkinIndex,
                                    outfitIndex: profile.avatarOutfitIndex,
                                    size: 64
                                )
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Your look")
                                        .font(.headline)
                                        .foregroundStyle(GameTheme.ink)
                                    Text("Choose skin tone and clothes")
                                        .font(.caption)
                                        .foregroundStyle(GameTheme.ink.opacity(0.68))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(GameTheme.ink.opacity(0.55))
                            }
                            .padding()
                            .owlGlassCard(radius: 16)
                        }
                        .buttonStyle(.plain)

                        achievementRow

                        VStack(alignment: .leading, spacing: 8) {
                            Text(course.name).font(.title3.bold()).foregroundStyle(GameTheme.ink)
                            Text("\(profile.text(.currentLevel)): \(progressStore.currentLevel(languageId: course.id, course: course))")
                                .foregroundStyle(GameTheme.ink.opacity(0.68))
                            let ids = LessonPathBuilder.orderedNodeIds(for: course)
                            let done = gameStore.completedCount(courseId: course.id, nodeIds: ids)
                            ProgressView(value: Double(done), total: Double(max(ids.count, 1)))
                                .tint(GameTheme.path)
                            Text("\(done)/\(ids.count) \(profile.text(.lessonsDone))")
                                .font(.caption)
                                .foregroundStyle(GameTheme.ink.opacity(0.68))
                        }
                        .padding()
                        .owlGlassCard(radius: 16)

                        Button { showLeaderboard = true } label: {
                            labelRow("Leaderboard", icon: "trophy.fill")
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            CustomCoachView(course: course)
                        } label: {
                            labelRow(profile.text(.aiCoach), icon: "sparkles")
                        }

                        Button {
                            showSettings = true
                        } label: {
                            labelRow(profile.text(.settings), icon: "gearshape.fill")
                        }
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .fullScreenCover(isPresented: $showStreak) {
                StreakCalendarView()
            }
            .sheet(isPresented: $showAvatar) {
                AvatarPickerView()
            }
            .fullScreenCover(isPresented: $showLeaderboard) {
                LeaderboardView(course: course)
            }
        }
    }

    private var achievementRow: some View {
        let unlocked = Set(gameStore.unlockedAchievements)
        let badges: [(String, String, String, Color)] = [
            ("first-stage", "First stage", "flag.fill", GameTheme.path),
            ("streak-3", "3-day streak", "flame.fill", .orange),
            ("streak-7", "7-day streak", "flame.circle.fill", GameTheme.gold),
            ("xp-100", "100 XP", "bolt.fill", GameTheme.gold),
            ("chest", "Chest opened", "shippingbox.fill", GameTheme.gem),
            ("perfect", "Perfect stage", "star.fill", GameTheme.gold)
        ]
        return VStack(alignment: .leading, spacing: 10) {
            Text("Achievements")
                .font(.headline)
                .foregroundStyle(GameTheme.ink)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(badges, id: \.0) { badge in
                        VStack(spacing: 6) {
                            AchievementBadgeIcon(symbol: badge.2, tint: badge.3, locked: !unlocked.contains(badge.0))
                            Text(badge.1)
                                .font(.caption2)
                                .foregroundStyle(GameTheme.ink.opacity(0.68))
                                .frame(width: 72)
                                .multilineTextAlignment(.center)
                        }
                    }
                }
            }
        }
        .padding()
        .owlGlassCard(radius: 16)
    }

    private func statBox(_ title: String, _ value: String, icon: String? = nil, image: String? = nil, tint: Color) -> some View {
        VStack(spacing: 6) {
            if let image {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
            } else if let icon {
                Image(systemName: icon).foregroundStyle(tint)
            }
            Text(value).font(.title2.bold().monospacedDigit()).foregroundStyle(GameTheme.ink)
            Text(title).font(.caption).foregroundStyle(GameTheme.ink.opacity(0.68))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .owlGlassCard(radius: 16)
    }

    private func labelRow(_ title: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(GameTheme.ink)
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(GameTheme.ink.opacity(0.55))
        }
        .padding()
        .owlGlassCard(radius: 14)
    }
}
