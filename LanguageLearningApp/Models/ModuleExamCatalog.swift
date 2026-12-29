import Foundation

struct ModuleExam: Identifiable, Hashable {
    let id: String
    let level: String
    let title: String
    let subtitle: String
    let examName: String
    let practices: [PracticeItem]

    var nodeId: String { "module-\(level)" }
}

enum ModuleExamSkill: String {
    case listening
    case reading
    case writing
    case speaking
}

struct ModuleExamPrompt: Hashable {
    let skill: ModuleExamSkill
    let prompt: String
    let speakText: String
    let answer: String
    let wrong: [String]
    let hint: String
}

enum ModuleExamCatalog {
    static let passMark = 60

    static var exams: [ModuleExam] {
        exams(for: UserProfileStore.shared.selectedCourseId)
    }

    static func exams(for courseId: String?) -> [ModuleExam] {
        let levels = courseId == "swedish"
            ? ["A0", "A1", "A2", "B1", "B2", "C1", "C2"]
            : ["A1", "A2", "B1", "B2", "C1", "C2"]
        return levels.compactMap { level in
            let practices = PracticePathCatalog.practices(for: courseId).filter { $0.level == level }
            guard !practices.isEmpty else { return nil }
            return ModuleExam(
                id: "module-\(level)",
                level: level,
                title: "\(level) module test",
                subtitle: "Listening, reading, writing, and speaking",
                examName: examName(for: level),
                practices: practices
            )
        }
    }

    static func exam(for level: String, courseId: String? = nil) -> ModuleExam? {
        exams(for: courseId ?? UserProfileStore.shared.selectedCourseId).first { $0.level == level }
    }

    static func exam(after practice: PracticeItem, courseId: String? = nil) -> ModuleExam? {
        let id = courseId ?? UserProfileStore.shared.selectedCourseId
        guard PracticePathCatalog.isLastPracticeOfLevel(practice, courseId: id) else { return nil }
        return exam(for: practice.level, courseId: id)
    }

    static func examName(for level: String, courseId: String) -> String {
        switch courseId {
        case "german":
            return level == "C2" ? "Goethe-style C2 classroom paper" : "Goethe-style \(level) classroom paper"
        case "french":
            return ["C1", "C2"].contains(level) ? "DALF-style \(level) classroom paper" : "DELF-style \(level) classroom paper"
        case "spanish":
            return "DELE-style \(level) classroom paper"
        case "ielts_english":
            return "Cambridge-style \(level) classroom paper"
        default:
            return "Swedex-style \(level) classroom paper"
        }
    }

    static func examName(for level: String) -> String {
        "\(level) classroom paper"
    }

    static func drills(for course: LanguageCourse, exam: ModuleExam) -> [DrillItem] {
        let prompts = ModuleExamBank.prompts(courseId: course.id, level: exam.level)
        return prompts.enumerated().map { index, item in
            drill(item, id: "\(exam.nodeId)-\(index)", course: course)
        }
    }

    private static func drill(_ item: ModuleExamPrompt, id: String, course: LanguageCourse) -> DrillItem {
        switch item.skill {
        case .listening:
            return DrillItem(
                id: id,
                kind: .listenSelect,
                prompt: item.prompt,
                hint: item.hint,
                speakText: item.speakText,
                options: ([item.answer] + item.wrong).shuffled(),
                answer: item.answer,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.speakText) = \(item.answer)"
            )
        case .reading:
            return DrillItem(
                id: id,
                kind: .selectMeaning,
                prompt: item.prompt,
                hint: item.hint,
                speakText: item.speakText,
                options: ([item.answer] + item.wrong).shuffled(),
                answer: item.answer,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: item.answer
            )
        case .writing:
            return DrillItem(
                id: id,
                kind: .typeListen,
                prompt: item.prompt,
                hint: item.hint,
                speakText: "",
                options: [],
                answer: item.answer,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: item.answer
            )
        case .speaking:
            return DrillItem(
                id: id,
                kind: .speak,
                prompt: item.prompt,
                hint: item.hint,
                speakText: item.speakText,
                options: [],
                answer: item.speakText,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: item.hint
            )
        }
    }
}
