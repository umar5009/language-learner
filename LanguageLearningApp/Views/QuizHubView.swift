import SwiftUI

/// Quiz hub: knowledge quiz + end-of-week speaking interview.
struct QuizHubView: View {
    let languageId: String
    let week: CourseWeek

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var progressStore: ProgressStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(profile.text(.level)): \(week.level)")
                        .font(.subheadline.bold())
                    Text(profile.text(.endOfWeekInterview))
                        .font(.caption)
                        .foregroundStyle(GameTheme.ink.opacity(0.68))
                    Text(profile.text(.passToUnlock))
                        .font(.caption2)
                        .foregroundStyle(GameTheme.ink.opacity(0.68))
                }
                .foregroundStyle(GameTheme.ink)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .owlGlassCard(radius: 18)

                Text(profile.text(.quizHub))
                    .font(.headline)
                    .foregroundStyle(GameTheme.ink)
                VStack(spacing: 0) {
                    NavigationLink {
                        QuizView(languageId: languageId, week: week)
                    } label: {
                        quizRow(
                            title: profile.text(.knowledgeQuiz),
                            icon: "checkmark.circle.fill",
                            skill: .quiz
                        )
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Color.white.opacity(0.45))
                    NavigationLink {
                        SpeakingPracticeView(languageId: languageId, week: week)
                    } label: {
                        quizRow(
                            title: profile.text(.speakingInterview),
                            icon: "mic.fill",
                            skill: .speaking
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 14)
                .owlGlassCard(radius: 18)

                Text(profile.text(.skillScores))
                    .font(.headline)
                    .foregroundStyle(GameTheme.ink)
                VStack(spacing: 0) {
                    scoreLine(skill: .quiz)
                    Divider().overlay(Color.white.opacity(0.45))
                    scoreLine(skill: .speaking)
                }
                .padding(.horizontal, 14)
                .owlGlassCard(radius: 18)
            }
            .padding(16)
        }
        .background(OwlCanvasBackground())
        .navigationTitle(profile.text(.quiz))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func quizRow(title: String, icon: String, skill: SkillKind) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            if let score = progressStore.skillScore(languageId: languageId, week: week.week, skill: skill) {
                Text("\(score)%")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(score >= ProgressStore.passThreshold ? .green : GameTheme.ink.opacity(0.6))
                if score >= ProgressStore.passThreshold {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                }
            } else {
                Text(profile.text(.notStarted))
                    .font(.caption)
                    .foregroundStyle(GameTheme.ink.opacity(0.6))
            }
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(GameTheme.ink.opacity(0.45))
        }
        .foregroundStyle(GameTheme.ink)
        .padding(.vertical, 12)
    }

    private func scoreLine(skill: SkillKind) -> some View {
        HStack {
            Label(profile.text(skill.l10nKey), systemImage: skill.icon)
            Spacer()
            if let score = progressStore.skillScore(languageId: languageId, week: week.week, skill: skill) {
                Text("\(score)%")
                    .font(.body.monospacedDigit().bold())
                    .foregroundStyle(score >= ProgressStore.passThreshold ? .green : GameTheme.ink)
            } else {
                Text("—").foregroundStyle(GameTheme.ink.opacity(0.55))
            }
        }
        .foregroundStyle(GameTheme.ink)
        .padding(.vertical, 10)
    }
}
