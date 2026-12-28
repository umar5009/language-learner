import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

/// Builds a fresh lesson word set at runtime for the learner's current level.
/// Uses the on-device model when it is available, otherwise a shuffled level pack.
enum LessonWordGenerator {
    static func drills(
        for node: LessonNode,
        week: CourseWeek,
        course: LanguageCourse,
        recentPercent: Int
    ) async -> [DrillItem] {
        if node.kind == .checkpoint {
            return LessonPathBuilder.cityDrills(week: week, course: course, unitIndex: node.unitIndex, node: node)
        }
        let local = LessonPathBuilder.drills(
            for: node,
            week: week,
            course: course,
            recentPercent: recentPercent
        )
        let band = CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: UserProfileStore.shared.ageBand)
        guard band == .sentence || band == .paragraph else {
            return local
        }
        guard node.kind == .words || node.kind == .phrases || node.kind == .review else {
            return local
        }
        let generated = await withTimeout(seconds: 4.5) {
            await aiDrills(for: node, week: week, course: course, recentPercent: recentPercent)
        }
        if let generated, generated.count >= 6 {
            return generated
        }
        return local
    }

    private static func withTimeout(seconds: Double, work: @escaping () async -> [DrillItem]?) async -> [DrillItem]? {
        await withTaskGroup(of: [DrillItem]?.self) { group in
            group.addTask { await work() }
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                return nil
            }
            let value = await group.next() ?? nil
            group.cancelAll()
            return value
        }
    }

    private static func aiDrills(
        for node: LessonNode,
        week: CourseWeek,
        course: LanguageCourse,
        recentPercent: Int
    ) async -> [DrillItem]? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), SystemLanguageModel.default.isAvailable {
            return await generateWithModel(node: node, week: week, course: course, recentPercent: recentPercent)
        }
        #endif
        return nil
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private static func generateWithModel(
        node: LessonNode,
        week: CourseWeek,
        course: LanguageCourse,
        recentPercent: Int
    ) async -> [DrillItem]? {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let level = ExamScoreMapper.cefrBase(from: week.level)
        let beginner = LessonPathBuilder.isBeginnerLevel(week: week, unitIndex: node.unitIndex)
        let vocab = week.vocabulary.map { "\($0.word) = \($0.translation)" }.joined(separator: "; ")
        let sentences = week.dialogue.map { "\($0.line) = \($0.translation)" }.joined(separator: "; ")
        let band = CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: UserProfileStore.shared.ageBand)
        let openingUnit = band == .alphabet || band == .words || band == .shortPhrase
        let boxRule = band == .shortPhrase
            ? "Use single words or short two-word phrases only. Do not ask for full sentences."
            : (beginner
                ? "Use short phrases and simple sentences that match \(level)."
                : "Use sentences that match \(level).")
        let difficulty = openingUnit
            ? "easy recognition and single words"
            : (recentPercent >= 90 ? "slightly harder combinations" : (recentPercent > 0 && recentPercent < 70 ? "easier single words and very short phrases" : "normal difficulty for this level"))
        let prompt = """
        Create a fresh practice set for a \(course.name) learner.
        CEFR level: \(level). Unit: \(week.title). Focus: \(week.focus).
        Difficulty: \(difficulty).
        \(boxRule)
        Stay inside this unit vocabulary and sentences.
        Vocabulary: \(vocab)
        Sentences: \(sentences)
        Return JSON only, an array of 8 objects:
        [{"target":"word or short phrase in \(course.name)","english":"English meaning","boxes":1}]
        boxes must be 1 or 2 for level 1, otherwise 1 to 4.
        Use only real \(course.name) words. Do not invent translations.
        \(openingUnit ? "Use single words only." : "Mix single words and short sentences.")
        """
        do {
            let session = LanguageModelSession(instructions: "You write beginner language-practice items. Reply with JSON only.")
            let response = try await session.respond(to: prompt)
            let pieces = parsePieces(response.content, languageCode: lang, beginner: beginner)
            guard pieces.count >= 4 else { return nil }
            return LessonPathBuilder.drills(
                from: pieces,
                node: node,
                week: week,
                course: course,
                recentPercent: recentPercent
            )
        } catch {
            return nil
        }
    }
    #endif

    private static func parsePieces(_ raw: String, languageCode: String, beginner: Bool) -> [LessonPiece] {
        let sliced: String
        if let start = raw.firstIndex(of: "["), let end = raw.lastIndex(of: "]") {
            sliced = String(raw[start...end])
        } else {
            return []
        }
        guard let data = sliced.data(using: .utf8),
              let rows = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return []
        }
        var pieces: [LessonPiece] = []
        var seen = Set<String>()
        for row in rows {
            let target = (row["target"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let english = (row["english"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !target.isEmpty, !english.isEmpty else { continue }
            let tokens = LessonPathBuilder.tokens(for: target, languageCode: languageCode)
            let boxes = min(max(tokens.count, 1), beginner ? 2 : 4)
            guard !tokens.isEmpty, tokens.count == boxes || (!beginner && tokens.count <= 4) else { continue }
            if beginner && tokens.count > 2 { continue }
            let key = target.lowercased()
            guard seen.insert(key).inserted else { continue }
            pieces.append(LessonPiece(target: tokens.prefix(boxes).joined(separator: languageCode == "ja" ? "" : " "), english: english, tokens: Array(tokens.prefix(boxes))))
        }
        return pieces
    }
}

struct LessonPiece: Hashable {
    let target: String
    let english: String
    let tokens: [String]
}
