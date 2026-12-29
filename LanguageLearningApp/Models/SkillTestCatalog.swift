import Foundation

struct BlockSkillTest: Identifiable, Hashable {
    let id: String
    let afterLessonCount: Int
    let title: String
    let subtitle: String
    let practices: [PracticeItem]

    var nodeId: String { "block-\(afterLessonCount)" }
}

enum SkillTestCatalog {
    static var blockTests: [BlockSkillTest] {
        blockTests(for: UserProfileStore.shared.selectedCourseId)
    }

    static func blockTests(for courseId: String?) -> [BlockSkillTest] {
        let practices = PracticePathCatalog.practices(for: courseId)
        var tests: [BlockSkillTest] = []
        var count = 3
        while count <= practices.count {
            let slice = Array(practices[(count - 3)..<count])
            tests.append(
                BlockSkillTest(
                    id: "block-\(count)",
                    afterLessonCount: count,
                    title: "Test after \(count) lessons",
                    subtitle: slice.map(\.title).joined(separator: " · "),
                    practices: slice
                )
            )
            count += 3
        }
        return tests
    }

    static func blockTest(afterLessonCount: Int, courseId: String? = nil) -> BlockSkillTest? {
        blockTests(for: courseId ?? UserProfileStore.shared.selectedCourseId).first { $0.afterLessonCount == afterLessonCount }
    }

    static func blockTest(containing practice: PracticeItem, courseId: String? = nil) -> BlockSkillTest? {
        blockTests(for: courseId ?? UserProfileStore.shared.selectedCourseId).first { $0.practices.contains(practice) && $0.practices.last?.id == practice.id }
    }

    static func lessonTestId(for practice: PracticeItem) -> String {
        "lesson-\(practice.id)"
    }

    static func marks(correct: Int, total: Int) -> Int {
        guard total > 0 else { return 0 }
        return Int((Double(correct) / Double(total) * 100).rounded())
    }

    static func marksLabel(correct: Int, total: Int) -> String {
        "\(marks(correct: correct, total: total))/100"
    }
}
