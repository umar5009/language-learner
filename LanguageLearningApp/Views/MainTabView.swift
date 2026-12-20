import SwiftUI

struct MainTabView: View {
    let courseId: String

    @EnvironmentObject var dataStore: LanguageDataStore
    @EnvironmentObject var profile: UserProfileStore

    @State private var tab: GameTab = .learn

    var body: some View {
        Group {
            if let course = dataStore.course(for: courseId) {
                VStack(spacing: 0) {
                    Group {
                        switch tab {
                        case .learn:
                            LearnPathView(course: course)
                        case .practice:
                            PracticeArcadeView(course: course)
                        case .talk:
                            AITalkView(course: course)
                        case .exams:
                            CourseDashboardView(courseId: course.id)
                        case .you:
                            GameProfileView(course: course)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    tabBar
                }
                .background(GameTheme.bg.ignoresSafeArea())
                .preferredColorScheme(.dark)
            } else {
                ContentUnavailableView(profile.text(.noCourseLoaded), systemImage: "exclamationmark.triangle")
            }
        }
    }

    private var tabBar: some View {
        HStack {
            tabButton(.learn, icon: "house.fill", title: profile.text(.learnTab))
            tabButton(.practice, icon: "shield.fill", title: profile.text(.practiceTab))
            tabButton(.talk, icon: "bubble.left.and.bubble.right.fill", title: profile.text(.talkTab))
            tabButton(.exams, icon: "flag.fill", title: profile.text(.examsTab))
            tabButton(.you, icon: "person.fill", title: profile.text(.youTab))
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(GameTheme.bgElevated)
    }

    private func tabButton(_ value: GameTab, icon: String, title: String) -> some View {
        Button {
            tab = value
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption2.bold())
            }
            .foregroundStyle(tab == value ? GameTheme.path : GameTheme.muted)
            .frame(maxWidth: .infinity)
        }
    }
}

private enum GameTab {
    case learn, practice, talk, exams, you
}
