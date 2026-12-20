import SwiftUI

struct GameProfileView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore
    @EnvironmentObject var progressStore: ProgressStore

    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                GameTheme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(profile.text(.youTab))
                            .font(.largeTitle.bold())
                            .foregroundStyle(GameTheme.text)

                        HStack(spacing: 10) {
                            statBox(profile.text(.streak), "\(gameStore.streak)", "flame.fill", .orange)
                            statBox("XP", "\(gameStore.xp)", "bolt.fill", GameTheme.gold)
                            statBox(profile.text(.hearts), "\(gameStore.hearts)", "heart.fill", GameTheme.heart)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text(course.name).font(.title3.bold()).foregroundStyle(GameTheme.text)
                            Text("\(profile.text(.currentLevel)): \(progressStore.currentLevel(languageId: course.id, course: course))")
                                .foregroundStyle(GameTheme.muted)
                            let ids = LessonPathBuilder.orderedNodeIds(for: course)
                            let done = gameStore.completedCount(courseId: course.id, nodeIds: ids)
                            ProgressView(value: Double(done), total: Double(max(ids.count, 1)))
                                .tint(GameTheme.path)
                            Text("\(done)/\(ids.count) \(profile.text(.lessonsDone))")
                                .font(.caption)
                                .foregroundStyle(GameTheme.muted)
                        }
                        .padding()
                        .background(GameTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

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
        }
    }

    private func statBox(_ title: String, _ value: String, _ icon: String, _ tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(value).font(.title2.bold().monospacedDigit()).foregroundStyle(GameTheme.text)
            Text(title).font(.caption).foregroundStyle(GameTheme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(GameTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func labelRow(_ title: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(GameTheme.text)
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(GameTheme.muted)
        }
        .padding()
        .background(GameTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
