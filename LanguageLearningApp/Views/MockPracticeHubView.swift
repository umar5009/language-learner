import SwiftUI

struct MockPracticeHubView: View {
    let languageId: String
    let week: CourseWeek

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var progressStore: ProgressStore

    private var mocks: MockExerciseSet { week.resolvedMockExercises }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(profile.text(.mockPracticeIntro))
                        .font(.subheadline)
                        .foregroundStyle(GameTheme.ink.opacity(0.75))
                    if week.level.contains("N5") || week.level.contains("N4") || week.level.contains("N3")
                        || week.level.contains("N2") || week.level.contains("N1") {
                        Text(profile.text(.jlptSkillsNote))
                            .font(.caption)
                            .foregroundStyle(GameTheme.ink.opacity(0.68))
                    }
                    if week.level.contains("TOPIK 1") || week.level.contains("TOPIK 2") {
                        Text(profile.text(.topikIWritingNote))
                            .font(.caption)
                            .foregroundStyle(GameTheme.ink.opacity(0.68))
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .owlGlassCard(radius: 18)

                skillSection(profile.text(.listening), items: mocks.listening.map { ($0.id, $0.title, "ear", AnyView(ListeningExerciseView(languageId: languageId, week: week.week, exercise: $0))) })
                skillSection(profile.text(.speaking), items: mocks.speaking.map { ($0.id, $0.title, "mic.fill", AnyView(SpeakingExerciseView(languageId: languageId, weekNumber: week.week, level: week.level, exercise: $0))) })
                skillSection(profile.text(.reading), items: mocks.reading.map { ($0.id, $0.title, "book.fill", AnyView(ReadingExerciseView(languageId: languageId, week: week.week, exercise: $0))) })
                skillSection(profile.text(.writing), items: mocks.writing.map { ($0.id, $0.title, "pencil.line", AnyView(WritingExerciseView(languageId: languageId, week: week.week, level: week.level, grammarTitle: week.grammar.title, exercise: $0))) })
            }
            .padding(16)
        }
        .background(OwlCanvasBackground())
        .navigationTitle(profile.text(.mockExercises))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func skillSection(_ title: String, items: [(String, String, String, AnyView)]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(GameTheme.ink)
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    NavigationLink {
                        item.3
                    } label: {
                        exerciseRow(item.1, id: item.0, icon: item.2)
                    }
                    .buttonStyle(.plain)
                    if index != items.count - 1 {
                        Divider().overlay(Color.white.opacity(0.45))
                    }
                }
            }
            .padding(.horizontal, 14)
            .owlGlassCard(radius: 18)
        }
    }

    private func exerciseRow(_ title: String, id: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            if let score = progressStore.exerciseScore(languageId: languageId, week: week.week, exerciseId: id) {
                Text("\(score)%")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(score >= ProgressStore.passThreshold ? .green : GameTheme.ink.opacity(0.6))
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
}
