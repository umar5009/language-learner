import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

struct TutorCorrection: Hashable {
    let original: String
    let corrected: String
    let explanation: String
    let hadMistake: Bool
}

struct TutorReply: Hashable {
    let reply: String
    let correction: TutorCorrection
    let usedOnDeviceModel: Bool
}

/// Conversation tutor: instant corrections and explanations adapted to the learner's level.
/// Uses Apple's on-device Foundation Model when available, otherwise a lesson-aware local tutor.
@MainActor
final class GenerativeTutor: ObservableObject {
    @Published private(set) var isThinking = false
    @Published private(set) var modelAvailable = false

    private var course: LanguageCourse?
    private var week: CourseWeek?
    private var uiLanguage = "en"
    private var history: [(role: String, text: String)] = []
    private var localSession: ConversationCoach.Session?

    #if canImport(FoundationModels)
    private var sessionBox: Any?
    #endif

    func start(course: LanguageCourse, week: CourseWeek, uiLanguage: String) {
        self.course = course
        self.week = week
        self.uiLanguage = uiLanguage
        history = []
        localSession = ConversationCoach.Session(
            courseId: course.id,
            level: week.level,
            weekTitle: week.title,
            prompts: week.interviewPrompts,
            vocabulary: week.vocabulary
        )
        _ = localSession?.opening()
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            modelAvailable = SystemLanguageModel.default.isAvailable
            if modelAvailable {
                sessionBox = LanguageModelSession(instructions: instructions())
            } else {
                sessionBox = nil
            }
        } else {
            modelAvailable = false
        }
        #else
        modelAvailable = false
        #endif
    }

    func openingLine() -> String {
        guard let course, let week else { return "Hello! Let's practise a short conversation." }
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let topic = spokenTitle(week.title)
        switch lang {
        case "es": return "¡Hola! Nivel \(ExamScoreMapper.cefrBase(from: week.level)). Hablemos de \(topic). ¿Cómo estás hoy?"
        case "de": return "Hallo! Niveau \(ExamScoreMapper.cefrBase(from: week.level)). Sprechen wir über \(topic). Wie geht es Ihnen?"
        case "fr": return "Bonjour ! Niveau \(ExamScoreMapper.cefrBase(from: week.level)). Parlons de \(topic). Comment allez-vous ?"
        case "ja": return "こんにちは。レベルは\(ExamScoreMapper.cefrBase(from: week.level))です。\(topic)について話しましょう。今日はどうですか。"
        case "ko": return "안녕하세요. 레벨은 \(ExamScoreMapper.cefrBase(from: week.level))입니다. \(topic)에 대해 이야기해 봅시다. 오늘 기분이 어때요?"
        case "cs": return "Dobrý den. Úroveň \(ExamScoreMapper.cefrBase(from: week.level)). Pojďme mluvit o tématu \(topic). Jak se máte?"
        case "fi": return "Hei! Taso \(ExamScoreMapper.cefrBase(from: week.level)). Puhutaan aiheesta \(topic). Mitä kuuluu?"
        default: return "Hello! This is \(ExamScoreMapper.cefrBase(from: week.level)). Let's talk about \(topic). How are you today?"
        }
    }

    func reply(to learnerText: String) async -> TutorReply {
        isThinking = true
        defer { isThinking = false }
        let trimmed = learnerText.trimmingCharacters(in: .whitespacesAndNewlines)
        history.append((role: "learner", text: trimmed))

        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), modelAvailable, let session = sessionBox as? LanguageModelSession {
            if let generated = await generateWithModel(session: session, learnerText: trimmed) {
                history.append((role: "tutor", text: generated.reply))
                return generated
            }
        }
        #endif

        let local = localReply(to: trimmed)
        history.append((role: "tutor", text: local.reply))
        return local
    }

    private func instructions() -> String {
        let level = ExamScoreMapper.cefrBase(from: week?.level ?? "A1")
        let language = course?.name ?? "the target language"
        let vocab = week?.vocabulary.map { "\($0.word) = \($0.translation)" }.joined(separator: "; ") ?? ""
        let grammar = week?.grammar.title ?? ""
        return """
        You are a patient \(language) conversation tutor.
        Learner CEFR level: \(level).
        Explain mistakes in \(uiLanguageName()), adapted to \(level): \
        A1/A2 = very short simple sentences; B1 = one clear rule plus an example; B2+ = precise grammar notes.
        Stay on this week's topic: \(week?.title ?? "").
        Target vocabulary: \(vocab).
        Grammar focus: \(grammar).
        Reply in \(language) at the learner's level, then give a correction.
        Always return compact JSON only:
        {"reply":"tutor line in the target language","corrected":"corrected learner sentence","hadMistake":true,"explanation":"short explanation"}
        Only set hadMistake to true for a real grammar, vocabulary, or word-order error.
        If the learner sentence is already correct, keep corrected exactly the same as their sentence and set hadMistake to false.
        Do not shorten a correct sentence. Do not invent grammar rules.
        Write explanation in \(uiLanguageName()).
        Keep reply to 1-2 short sentences and end with a question.
        """
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private func generateWithModel(session: LanguageModelSession, learnerText: String) async -> TutorReply? {
        let prompt = """
        Learner said: \(learnerText)
        Recent turns: \(history.suffix(6).map { "\($0.role): \($0.text)" }.joined(separator: " | "))
        Return JSON only.
        """
        do {
            let response = try await session.respond(to: prompt)
            return parseModelJSON(response.content, original: learnerText)
        } catch {
            return nil
        }
    }
    #endif

    private func parseModelJSON(_ raw: String, original: String) -> TutorReply? {
        let sliced: String
        if let start = raw.firstIndex(of: "{"), let end = raw.lastIndex(of: "}") {
            sliced = String(raw[start...end])
        } else {
            sliced = raw
        }
        guard let data = sliced.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let reply = obj["reply"] as? String, !reply.isEmpty else {
            return nil
        }
        var corrected = (obj["corrected"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? original
        if corrected.isEmpty { corrected = original }
        var explanation = (obj["explanation"] as? String) ?? ""
        var hadMistake = (obj["hadMistake"] as? Bool) ?? (corrected != original)
        if SpeechPracticeEngine.similarity(original, corrected) >= 92 {
            hadMistake = false
            corrected = original
        }
        // Keep a correct longer sentence instead of a shorter rewrite.
        if hadMistake, corrected.count + 8 < original.count, SpeechPracticeEngine.similarity(original, corrected) < 70 {
            let local = GrammarCoach.analyze(
                text: original,
                expected: nil,
                languageCode: GrammarCoach.languageCode(forCourseId: course?.id ?? ""),
                weekGrammarTitle: nil
            )
            if local.issues.filter({ $0.kind != .style }).isEmpty {
                hadMistake = false
                corrected = original
                explanation = defaultGoodExplanation()
            }
        }
        if !hadMistake {
            corrected = original
            if explanation.isEmpty { explanation = defaultGoodExplanation() }
        }
        let correction = TutorCorrection(
            original: original,
            corrected: corrected,
            explanation: explanation.isEmpty ? defaultGoodExplanation() : explanation,
            hadMistake: hadMistake
        )
        return TutorReply(reply: reply, correction: correction, usedOnDeviceModel: true)
    }

    private func localReply(to learnerText: String) -> TutorReply {
        let courseId = course?.id ?? "ielts_english"
        let lang = GrammarCoach.languageCode(forCourseId: courseId)
        let report = GrammarCoach.analyze(
            text: learnerText,
            expected: nil,
            languageCode: lang,
            weekGrammarTitle: week?.grammar.title
        )
        let closest = closestModel(to: learnerText)
        let similarity = closest.map { SpeechPracticeEngine.similarity(learnerText, $0) } ?? 0
        var corrected = report.correctedText
        if let closest, similarity >= 55, similarity < 92 {
            corrected = closest
        }
        let hadMistake = SpeechPracticeEngine.similarity(learnerText, corrected) < 92 || !report.issues.filter { $0.kind != .style }.isEmpty
        let explanation = levelExplanation(
            original: learnerText,
            corrected: corrected,
            issues: report.issues,
            similarity: similarity
        )
        let reply = localFollowUp(after: hadMistake ? corrected : learnerText)
        return TutorReply(
            reply: reply,
            correction: TutorCorrection(
                original: learnerText,
                corrected: hadMistake ? corrected : learnerText,
                explanation: explanation,
                hadMistake: hadMistake
            ),
            usedOnDeviceModel: false
        )
    }

    private func closestModel(to text: String) -> String? {
        guard let week else { return nil }
        let candidates = week.vocabulary.map(\.example) + week.dialogue.map(\.line) + [week.grammar.example] + week.interviewPrompts.map(\.modelAnswer)
        var best = ""
        var score = 0
        for sentence in candidates where !sentence.isEmpty {
            let value = SpeechPracticeEngine.similarity(text, sentence)
            if value > score {
                score = value
                best = sentence
            }
        }
        return score >= 28 ? best : nil
    }

    private func localFollowUp(after text: String) -> String {
        if localSession == nil, let course, let week {
            localSession = ConversationCoach.Session(
                courseId: course.id,
                level: week.level,
                weekTitle: week.title,
                prompts: week.interviewPrompts,
                vocabulary: week.vocabulary
            )
            _ = localSession?.opening()
        }
        return localSession?.reply(to: text).utterance ?? "Can you say a little more?"
    }

    private func levelExplanation(original: String, corrected: String, issues: [GrammarIssue], similarity: Int) -> String {
        let level = ExamScoreMapper.cefrBase(from: week?.level ?? "A1")
        let grammar = week?.grammar.title ?? "this week's grammar"
        if SpeechPracticeEngine.similarity(original, corrected) >= 92, issues.filter({ $0.kind != .style }).isEmpty {
            switch level {
            case "A1", "A2": return "Good. Your sentence is clear. Keep using short full sentences."
            case "B1": return "Clear and understandable. Next, add one detail or a reason."
            default: return "Natural enough for this level. You can now vary the wording or add a linker."
            }
        }
        let issueText = issues.prefix(2).map(\.message).joined(separator: " ")
        switch level {
        case "A1", "A2":
            return "Try this: \(corrected). \(issueText) This week we practise \(grammar)."
        case "B1":
            return "A more natural version is: \(corrected). \(issueText) Check \(grammar), then say the corrected line once."
        default:
            return "Correction: \(corrected). \(issueText) At \(level), watch agreement, word order, and register. Focus: \(grammar)."
        }
    }

    private func defaultGoodExplanation() -> String {
        "That works at your level. Keep going with a full sentence."
    }

    private func uiLanguageName() -> String {
        RegionalLanguage.matching(code: uiLanguage).name
    }

    private func spokenTitle(_ title: String) -> String {
        guard let paren = title.firstIndex(of: "(") else { return title }
        let trimmed = title[..<paren].trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? title : String(trimmed)
    }
}
