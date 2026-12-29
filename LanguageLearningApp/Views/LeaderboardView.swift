import SwiftUI

struct LeaderboardEntry: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let marks: Int
    let scoreLabel: String
    let kind: String
}

struct LeaderboardView: View {
    let course: LanguageCourse

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var gameStore: GameStore

    private var entries: [LeaderboardEntry] {
        var items: [LeaderboardEntry] = []
        for practice in PracticePathCatalog.practices {
            let testId = SkillTestCatalog.lessonTestId(for: practice)
            guard let result = gameStore.testResult(courseId: course.id, testId: testId) else { continue }
            items.append(
                LeaderboardEntry(
                    id: testId,
                    title: practice.title,
                    detail: "Lesson test · \(practice.level)",
                    marks: result.marks,
                    scoreLabel: "\(result.correct)/\(result.total)",
                    kind: "Lesson"
                )
            )
        }
        for test in SkillTestCatalog.blockTests {
            guard let result = gameStore.testResult(courseId: course.id, testId: test.id) else { continue }
            items.append(
                LeaderboardEntry(
                    id: test.id,
                    title: test.title,
                    detail: test.subtitle,
                    marks: result.marks,
                    scoreLabel: "\(result.correct)/\(result.total)",
                    kind: "3 lessons"
                )
            )
        }
        for exam in ModuleExamCatalog.exams {
            guard let result = gameStore.testResult(courseId: course.id, testId: exam.id) else { continue }
            items.append(
                LeaderboardEntry(
                    id: exam.id,
                    title: exam.title,
                    detail: ModuleExamCatalog.examName(for: exam.level, courseId: course.id),
                    marks: result.marks,
                    scoreLabel: "\(result.correct)/\(result.total)",
                    kind: "Module"
                )
            )
        }
        return items.sorted {
            if $0.marks == $1.marks { return $0.title < $1.title }
            return $0.marks > $1.marks
        }
    }

    private var latest: LeaderboardEntry? {
        var found: LeaderboardEntry?
        for practice in PracticePathCatalog.practices {
            let testId = SkillTestCatalog.lessonTestId(for: practice)
            if let result = gameStore.testResult(courseId: course.id, testId: testId) {
                found = LeaderboardEntry(
                    id: testId,
                    title: practice.title,
                    detail: "Latest lesson test",
                    marks: result.marks,
                    scoreLabel: "\(result.correct)/\(result.total)",
                    kind: "Lesson"
                )
            }
            if let test = SkillTestCatalog.blockTest(containing: practice),
               let result = gameStore.testResult(courseId: course.id, testId: test.id) {
                found = LeaderboardEntry(
                    id: test.id,
                    title: test.title,
                    detail: "Latest 3-lesson test",
                    marks: result.marks,
                    scoreLabel: "\(result.correct)/\(result.total)",
                    kind: "3 lessons"
                )
            }
            if let exam = ModuleExamCatalog.exam(after: practice),
               let result = gameStore.testResult(courseId: course.id, testId: exam.id) {
                found = LeaderboardEntry(
                    id: exam.id,
                    title: exam.title,
                    detail: "Latest module test",
                    marks: result.marks,
                    scoreLabel: "\(result.correct)/\(result.total)",
                    kind: "Module"
                )
            }
        }
        return found
    }

    private var averageMarks: Int {
        guard !entries.isEmpty else { return 0 }
        return Int((Double(entries.map(\.marks).reduce(0, +)) / Double(entries.count)).rounded())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.90, green: 0.95, blue: 0.93).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        marksFront
                        ranking
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private var marksFront: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your marks")
                .font(.headline)
                .foregroundStyle(Color(red: 0.10, green: 0.22, blue: 0.24))
            HStack(spacing: 10) {
                markBox(title: "Latest", value: latest.map { "\($0.marks)" } ?? "—", caption: latest?.title ?? "No test yet")
                markBox(title: "Average", value: entries.isEmpty ? "—" : "\(averageMarks)", caption: "Out of 100")
                markBox(title: "Tests", value: "\(entries.count)", caption: "Marked")
            }
            if let latest {
                Text("Latest result: \(latest.marks)/100 · \(latest.scoreLabel) on \(latest.title)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color(red: 0.22, green: 0.40, blue: 0.38))
            } else {
                Text("Finish a lesson test to put your marks here.")
                    .font(.caption)
                    .foregroundStyle(Color(red: 0.32, green: 0.42, blue: 0.44))
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var ranking: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ranked by marks")
                .font(.headline)
                .foregroundStyle(Color(red: 0.10, green: 0.22, blue: 0.24))
            if entries.isEmpty {
                Text("Lesson tests and 3-lesson tests appear here after they are marked.")
                    .font(.subheadline)
                    .foregroundStyle(Color(red: 0.32, green: 0.42, blue: 0.44))
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(index == 0 ? Color(red: 0.98, green: 0.58, blue: 0.12) : Color(red: 0.18, green: 0.56, blue: 0.52)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title)
                                .font(.headline)
                                .foregroundStyle(Color(red: 0.10, green: 0.20, blue: 0.22))
                            Text(entry.detail)
                                .font(.caption)
                                .foregroundStyle(Color(red: 0.34, green: 0.42, blue: 0.44))
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(entry.marks)/100")
                                .font(.headline.bold())
                                .foregroundStyle(Color(red: 0.12, green: 0.42, blue: 0.36))
                            Text(entry.scoreLabel)
                                .font(.caption)
                                .foregroundStyle(Color(red: 0.34, green: 0.42, blue: 0.44))
                        }
                    }
                    .padding(12)
                    .background(Color.white.opacity(0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }

    private func markBox(title: String, value: String, caption: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color(red: 0.32, green: 0.42, blue: 0.44))
            Text(value)
                .font(.title.bold())
                .foregroundStyle(Color(red: 0.10, green: 0.28, blue: 0.30))
            Text(caption)
                .font(.caption2)
                .foregroundStyle(Color(red: 0.34, green: 0.42, blue: 0.44))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(red: 0.95, green: 0.97, blue: 0.96))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
