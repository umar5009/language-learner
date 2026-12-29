import SwiftUI

struct RootView: View {
    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var dataStore: LanguageDataStore
    @EnvironmentObject var progressStore: ProgressStore

    @State private var showLaunch = true

    var body: some View {
        ZStack {
            OwlCanvasBackground()
            if showLaunch {
                LaunchView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        showLaunch = false
                    }
                }
            } else if profile.hasCompletedOnboarding, let courseId = profile.selectedCourseId {
                MainTabView(courseId: courseId)
            } else {
                OnboardingView()
            }
        }
        .fontDesign(.rounded)
        .preferredColorScheme(.light)
        .onAppear {
            if let courseId = profile.selectedCourseId {
                _ = dataStore.course(for: courseId)
            }
        }
    }
}
