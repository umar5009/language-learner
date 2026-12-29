import SwiftUI

struct WeekDetailView: View {
    let languageId: String
    let week: CourseWeek

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var progressStore: ProgressStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(week.title).font(.headline)
                    HStack {
                        Text("\(profile.text(.level)): \(week.level)")
                        if progressStore.didPassSpeaking(languageId: languageId, week: week.week) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(GameTheme.ink.opacity(0.7))
                    Text(week.focus).font(.subheadline)
                    if let avg = progressStore.weekAverage(languageId: languageId, week: week.week) {
                        Text("\(profile.text(.averageScore)): \(avg)%")
                            .font(.caption.bold())
                            .foregroundStyle(GameTheme.path)
                    }
                }
                .foregroundStyle(GameTheme.ink)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .owlGlassCard(radius: 18)

                Text(profile.text(.skills))
                    .font(.headline)
                    .foregroundStyle(GameTheme.ink)
                VStack(spacing: 0) {
                    skillLink(.study, icon: "books.vertical.fill", destination: AnyView(
                        StudyMaterialsView(languageId: languageId, week: week)
                    ))
                    Divider().overlay(Color.white.opacity(0.45))
                    skillLink(.listening, icon: SkillKind.listening.icon, destination: AnyView(
                        ListeningPracticeView(languageId: languageId, week: week)
                    ), skill: .listening)
                    Divider().overlay(Color.white.opacity(0.45))
                    skillLink(.reading, icon: SkillKind.reading.icon, destination: AnyView(
                        ReadingPracticeView(languageId: languageId, week: week)
                    ), skill: .reading)
                    Divider().overlay(Color.white.opacity(0.45))
                    skillLink(.writing, icon: SkillKind.writing.icon, destination: AnyView(
                        WritingPracticeView(languageId: languageId, week: week)
                    ), skill: .writing)
                }
                .padding(.horizontal, 14)
                .owlGlassCard(radius: 18)

                Text(profile.text(.quiz))
                    .font(.headline)
                    .foregroundStyle(GameTheme.ink)
                VStack(spacing: 0) {
                    NavigationLink {
                        QuizHubView(languageId: languageId, week: week)
                    } label: {
                        HStack {
                            Label(profile.text(.quizHub), systemImage: "list.clipboard.fill")
                            Spacer()
                            quizStatusBadge
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(GameTheme.ink.opacity(0.45))
                        }
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Color.white.opacity(0.45))
                    NavigationLink {
                        SpeakingPracticeView(languageId: languageId, week: week)
                    } label: {
                        HStack {
                            Label(profile.text(.speakingInterview), systemImage: "mic.fill")
                            Spacer()
                            if let score = progressStore.skillScore(languageId: languageId, week: week.week, skill: .speaking) {
                                Text("\(score)%")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(score >= ProgressStore.passThreshold ? .green : GameTheme.ink.opacity(0.6))
                                if score >= ProgressStore.passThreshold {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                }
                            }
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(GameTheme.ink.opacity(0.45))
                        }
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(GameTheme.ink)
                .padding(.horizontal, 14)
                .owlGlassCard(radius: 18)

                Text(profile.text(.skillScores))
                    .font(.headline)
                    .foregroundStyle(GameTheme.ink)
                VStack(spacing: 0) {
                    ForEach(SkillKind.allCases, id: \.self) { skill in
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
                        .padding(.vertical, 10)
                        if skill != SkillKind.allCases.last {
                            Divider().overlay(Color.white.opacity(0.45))
                        }
                    }
                }
                .foregroundStyle(GameTheme.ink)
                .padding(.horizontal, 14)
                .owlGlassCard(radius: 18)
            }
            .padding(16)
        }
        .background(OwlCanvasBackground())
        .navigationTitle("\(profile.text(.week)) \(week.week)")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var quizStatusBadge: some View {
        let quiz = progressStore.skillScore(languageId: languageId, week: week.week, skill: .quiz)
        let speaking = progressStore.skillScore(languageId: languageId, week: week.week, skill: .speaking)
        if let quiz, let speaking {
            Text("\(max(quiz, speaking))%")
                .font(.caption.monospacedDigit())
                .foregroundStyle(GameTheme.ink.opacity(0.6))
        }
    }

    private func skillLink(_ key: L10n.Key, icon: String, destination: AnyView, skill: SkillKind? = nil) -> some View {
        NavigationLink {
            destination
        } label: {
            HStack {
                Label(profile.text(key), systemImage: icon)
                Spacer()
                if let skill, let score = progressStore.skillScore(languageId: languageId, week: week.week, skill: skill) {
                    Text("\(score)%")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(GameTheme.ink.opacity(0.6))
                }
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.ink.opacity(0.45))
            }
            .foregroundStyle(GameTheme.ink)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }
}
