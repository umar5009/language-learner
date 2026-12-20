import Foundation

enum LessonNodeKind: String, Codable, Hashable {
    case words
    case phrases
    case grammar
    case listenSpeak
    case review
    case checkpoint

    var icon: String {
        switch self {
        case .words: return "textformat.abc"
        case .phrases: return "text.bubble.fill"
        case .grammar: return "book.fill"
        case .listenSpeak: return "mic.fill"
        case .review: return "star.fill"
        case .checkpoint: return "flag.checkered"
        }
    }
}

struct LessonNode: Identifiable, Hashable {
    let id: String
    let unitIndex: Int
    let weekNumber: Int
    let kind: LessonNodeKind
    let title: String
    let subtitle: String
}

struct LessonUnit: Identifiable, Hashable {
    let id: String
    let index: Int
    let weekNumber: Int
    let level: String
    let title: String
    let focus: String
    let nodes: [LessonNode]
}

enum DrillKind: String, Hashable {
    case selectMeaning
    case selectWord
    case listenSelect
    case wordBank
    case fillBlank
    case speak
    case matchPairs
    case compare
    case typeListen
}

struct MatchPair: Hashable, Identifiable {
    var id: String { left + right }
    let left: String
    let right: String
}

struct DrillItem: Identifiable, Hashable {
    let id: String
    let kind: DrillKind
    let prompt: String
    let hint: String
    let speakText: String
    let options: [String]
    let answer: String
    let tiles: [String]
    let pairs: [MatchPair]
    let compareLeft: String
    let compareRight: String
    let explanation: String
}

enum LessonPathBuilder {
    static func units(for course: LanguageCourse) -> [LessonUnit] {
        course.weeks.enumerated().map { index, week in
            let unitIndex = index + 1
            let nodes: [LessonNode] = [
                node(week: week, unit: unitIndex, kind: .words, title: "Words", subtitle: week.vocabulary.prefix(3).map(\.word).joined(separator: " · ")),
                node(week: week, unit: unitIndex, kind: .phrases, title: "Phrases", subtitle: week.dialogue.first?.line ?? week.title),
                node(week: week, unit: unitIndex, kind: .grammar, title: "Grammar", subtitle: week.grammar.title),
                node(week: week, unit: unitIndex, kind: .listenSpeak, title: "Listen & speak", subtitle: "Hear it, then say it"),
                node(week: week, unit: unitIndex, kind: .review, title: "Unit review", subtitle: "Mix of this unit"),
                node(week: week, unit: unitIndex, kind: .checkpoint, title: "Checkpoint", subtitle: "Unlock the next unit")
            ]
            return LessonUnit(
                id: "u\(week.week)",
                index: unitIndex,
                weekNumber: week.week,
                level: week.level,
                title: week.title,
                focus: week.focus,
                nodes: nodes
            )
        }
    }

    static func orderedNodeIds(for course: LanguageCourse) -> [String] {
        units(for: course).flatMap { $0.nodes.map(\.id) }
    }

    static func week(for node: LessonNode, in course: LanguageCourse) -> CourseWeek? {
        course.weeks.first { $0.week == node.weekNumber }
    }

    static func drills(for node: LessonNode, week: CourseWeek, course: LanguageCourse) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let pack = LevelExerciseBank.pack(for: course, week: week)
        switch node.kind {
        case .words:
            return wordDrills(week: week, lang: lang, pack: pack)
        case .phrases:
            return phraseDrills(week: week, lang: lang, pack: pack)
        case .grammar:
            return grammarDrills(week: week, lang: lang)
        case .listenSpeak:
            return listenSpeakDrills(week: week, lang: lang)
        case .review, .checkpoint:
            return reviewDrills(week: week, lang: lang, pack: pack, hard: node.kind == .checkpoint)
        }
    }

    static func practiceMix(course: LanguageCourse, completedWeeks: [CourseWeek]) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let weeks = completedWeeks.isEmpty ? Array(course.weeks.prefix(1)) : completedWeeks
        var items: [DrillItem] = []
        for week in weeks.suffix(3) {
            let pack = LevelExerciseBank.pack(for: course, week: week)
            items.append(contentsOf: wordDrills(week: week, lang: lang, pack: pack).prefix(2))
            items.append(contentsOf: phraseDrills(week: week, lang: lang, pack: pack).prefix(2))
            items.append(contentsOf: listenSpeakDrills(week: week, lang: lang).prefix(2))
        }
        return Array(items.shuffled().prefix(10))
    }

    private static func node(week: CourseWeek, unit: Int, kind: LessonNodeKind, title: String, subtitle: String) -> LessonNode {
        LessonNode(
            id: "w\(week.week)-\(kind.rawValue)",
            unitIndex: unit,
            weekNumber: week.week,
            kind: kind,
            title: title,
            subtitle: subtitle
        )
    }

    private static func wordDrills(week: CourseWeek, lang: String, pack: LevelExercisePack) -> [DrillItem] {
        let vocab = week.vocabulary.isEmpty ? pack.words : week.vocabulary
        var items: [DrillItem] = []
        for (idx, item) in vocab.enumerated() {
            let meaningOptions = distractors(correct: item.translation, pool: vocab.map(\.translation), count: 3)
            items.append(DrillItem(
                id: "w\(week.week)-sel-\(idx)",
                kind: .selectMeaning,
                prompt: item.word,
                hint: "Choose the meaning",
                speakText: item.word,
                options: meaningOptions,
                answer: item.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.word) means \(item.translation). Example: \(item.example)"
            ))
            let wordOptions = distractors(correct: item.word, pool: vocab.map(\.word), count: 3)
            items.append(DrillItem(
                id: "w\(week.week)-rev-\(idx)",
                kind: .selectWord,
                prompt: item.translation,
                hint: "Choose the matching word",
                speakText: item.word,
                options: wordOptions,
                answer: item.word,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.translation) → \(item.word)"
            ))
        }
        var session = Array(items.prefix(8))
        let matchSource = vocab.count >= 4 ? vocab : pack.words
        if matchSource.count >= 2 {
            let slice = Array(matchSource.prefix(4))
            session.append(matchDrill(id: "w\(week.week)-match", pairs: slice.map { MatchPair(left: $0.word, right: $0.translation) }))
        }
        if let first = vocab.first {
            session.append(speakDrill(id: "w\(week.week)-speak-word", text: first.example.isEmpty ? first.word : first.example, hint: first.translation))
        }
        return session
    }

    private static func phraseDrills(week: CourseWeek, lang: String, pack: LevelExercisePack) -> [DrillItem] {
        var items: [DrillItem] = []
        let sentences = week.dialogue.isEmpty
            ? pack.sentences.map { DialogueLine(speaker: "A", line: $0.target, translation: $0.english) }
            : week.dialogue
        for (idx, line) in sentences.enumerated() {
            items.append(DrillItem(
                id: "w\(week.week)-listen-\(idx)",
                kind: .listenSelect,
                prompt: line.line,
                hint: "Listen, then choose the meaning",
                speakText: line.line,
                options: distractors(correct: line.translation, pool: week.dialogue.map(\.translation) + week.vocabulary.map(\.translation), count: 3),
                answer: line.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: line.translation
            ))
            let tiles = tokens(for: line.line, languageCode: lang)
            if tiles.count >= 2 {
                items.append(DrillItem(
                    id: "w\(week.week)-bank-\(idx)",
                    kind: .wordBank,
                    prompt: line.translation,
                    hint: "Build the sentence",
                    speakText: line.line,
                    options: [],
                    answer: line.line,
                    tiles: tiles.shuffled(),
                    pairs: [],
                    compareLeft: "",
                    compareRight: "",
                    explanation: line.line
                ))
            }
            items.append(speakDrill(id: "w\(week.week)-speak-line-\(idx)", text: line.line, hint: line.translation))
        }
        let matchSource = week.vocabulary.count >= 2 ? week.vocabulary : pack.words
        if matchSource.count >= 2 {
            items.insert(matchDrill(id: "w\(week.week)-phrase-match", pairs: Array(matchSource.prefix(4)).map { MatchPair(left: $0.word, right: $0.translation) }), at: 0)
        }
        return Array(items.prefix(10))
    }

    private static func grammarDrills(week: CourseWeek, lang: String) -> [DrillItem] {
        var items: [DrillItem] = []
        let example = week.grammar.example
        items.append(DrillItem(
            id: "w\(week.week)-g-select",
            kind: .selectMeaning,
            prompt: week.grammar.title,
            hint: "What does this grammar point do?",
            speakText: example,
            options: distractors(correct: shortExplanation(week.grammar.explanation), pool: [
                shortExplanation(week.grammar.explanation),
                "It only names people.",
                "It is used for past travel only.",
                "It replaces every verb."
            ], count: 3),
            answer: shortExplanation(week.grammar.explanation),
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: week.grammar.explanation
        ))

        let sentences = splitSentences(example)
        for (idx, sentence) in sentences.enumerated() {
            if let blank = blanked(sentence, vocab: week.vocabulary, lang: lang) {
                items.append(blank)
            }
            let wrong = scrambleGrammar(sentence, lang: lang)
            if wrong != sentence {
                let leftFirst = idx % 2 == 0
                items.append(DrillItem(
                    id: "w\(week.week)-cmp-\(idx)",
                    kind: .compare,
                    prompt: "Which sentence is correct?",
                    hint: week.grammar.title,
                    speakText: sentence,
                    options: [],
                    answer: sentence,
                    tiles: [],
                    pairs: [],
                    compareLeft: leftFirst ? sentence : wrong,
                    compareRight: leftFirst ? wrong : sentence,
                    explanation: week.grammar.explanation
                ))
            }
            items.append(speakDrill(id: "w\(week.week)-g-speak-\(idx)", text: sentence, hint: week.grammar.title))
        }

        if let line = week.dialogue.first {
            items.append(DrillItem(
                id: "w\(week.week)-g-type",
                kind: .typeListen,
                prompt: line.translation,
                hint: "Type what you hear",
                speakText: line.line,
                options: [],
                answer: line.line,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: line.line
            ))
        }
        return Array(items.prefix(10))
    }

    private static func listenSpeakDrills(week: CourseWeek, lang: String) -> [DrillItem] {
        var items: [DrillItem] = []
        for (idx, line) in week.dialogue.enumerated() {
            items.append(DrillItem(
                id: "w\(week.week)-ls-listen-\(idx)",
                kind: .listenSelect,
                prompt: line.line,
                hint: "Tap the speaker, then choose",
                speakText: line.line,
                options: distractors(correct: line.translation, pool: week.dialogue.map(\.translation), count: 3),
                answer: line.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(line.line) = \(line.translation)"
            ))
            items.append(speakDrill(id: "w\(week.week)-ls-speak-\(idx)", text: line.line, hint: "Say this sentence"))
            items.append(DrillItem(
                id: "w\(week.week)-ls-type-\(idx)",
                kind: .typeListen,
                prompt: "Type the sentence you hear",
                hint: line.translation,
                speakText: line.line,
                options: [],
                answer: line.line,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: line.line
            ))
        }
        return Array(items.prefix(10))
    }

    private static func reviewDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, hard: Bool) -> [DrillItem] {
        var items = wordDrills(week: week, lang: lang, pack: pack)
        items.append(contentsOf: phraseDrills(week: week, lang: lang, pack: pack))
        items.append(contentsOf: grammarDrills(week: week, lang: lang))
        var mixed = items.shuffled()
        if hard {
            mixed = mixed.filter { $0.kind != .matchPairs }
        }
        let matchSource = pack.words.count >= 2 ? pack.words : week.vocabulary
        if matchSource.count >= 2 {
            mixed.insert(matchDrill(id: "w\(week.week)-review-match", pairs: Array(matchSource.prefix(4)).map { MatchPair(left: $0.word, right: $0.translation) }), at: 0)
        }
        return Array(mixed.prefix(hard ? 12 : 10))
    }

    private static func matchDrill(id: String, pairs: [MatchPair]) -> DrillItem {
        DrillItem(
            id: id,
            kind: .matchPairs,
            prompt: "Match the words",
            hint: "Draw a line between each word and its English meaning",
            speakText: "",
            options: [],
            answer: "",
            tiles: [],
            pairs: pairs,
            compareLeft: "",
            compareRight: "",
            explanation: "Each word on the left matches the English word on the right."
        )
    }

    private static func speakDrill(id: String, text: String, hint: String) -> DrillItem {
        DrillItem(
            id: id,
            kind: .speak,
            prompt: text,
            hint: hint,
            speakText: text,
            options: [],
            answer: text,
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: "Listen, then say the sentence."
        )
    }

    private static func blanked(_ sentence: String, vocab: [VocabItem], lang: String) -> DrillItem? {
        let tokens = tokens(for: sentence, languageCode: lang)
        guard tokens.count >= 2 else { return nil }
        let target = vocab.map { headword($0.word) }.first { word in
            tokens.contains { $0.localizedCaseInsensitiveContains(word) || word.localizedCaseInsensitiveContains($0) }
        } ?? tokens[tokens.count / 2]
        let blankedTokens = tokens.map { token -> String in
            token.localizedCaseInsensitiveContains(target) || target.localizedCaseInsensitiveContains(token) ? "____" : token
        }
        let prompt = blankedTokens.joined(separator: lang == "ja" ? "" : " ")
        let pool = vocab.map { headword($0.word) } + tokens
        return DrillItem(
            id: "blank-\(sentence.hashValue)",
            kind: .fillBlank,
            prompt: prompt,
            hint: "Fill in the blank",
            speakText: sentence,
            options: distractors(correct: target, pool: pool, count: 3),
            answer: target,
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: sentence
        )
    }

    static func tokens(for sentence: String, languageCode: String) -> [String] {
        let cleaned = sentence
            .replacingOccurrences(of: "¡", with: "")
            .replacingOccurrences(of: "¿", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.contains(where: { $0.isWhitespace }) {
            return cleaned
                .components(separatedBy: .whitespacesAndNewlines)
                .map { $0.trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.symbols)) }
                .filter { !$0.isEmpty }
        }
        if languageCode == "ja" || languageCode == "zh" {
            return strideChunks(cleaned.filter { !$0.isPunctuation && !$0.isWhitespace }, size: 2)
        }
        if languageCode == "ko" {
            return cleaned
                .components(separatedBy: .whitespacesAndNewlines)
                .filter { !$0.isEmpty }
        }
        return cleaned
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    static func answersMatch(_ given: String, _ expected: String) -> Bool {
        SpeechPracticeEngine.similarity(given, expected) >= 82
            || given.trimmingCharacters(in: .whitespacesAndNewlines)
                .localizedCaseInsensitiveCompare(expected.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame
    }

    private static func distractors(correct: String, pool: [String], count: Int) -> [String] {
        var options = [correct]
        for item in pool.shuffled() where options.count < count + 1 {
            let trimmed = item.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty, !options.contains(where: { $0.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }) {
                options.append(trimmed)
            }
        }
        while options.count < min(count + 1, 4) {
            options.append("—")
        }
        return options.shuffled()
    }

    private static func splitSentences(_ text: String) -> [String] {
        let parts = text.components(separatedBy: CharacterSet(charactersIn: ".!?。！？"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count >= 2 }
        return parts.isEmpty ? [text] : parts
    }

    private static func scrambleGrammar(_ sentence: String, lang: String) -> String {
        var tokens = tokens(for: sentence, languageCode: lang)
        guard tokens.count >= 3 else { return sentence + " ?" }
        tokens.swapAt(0, min(2, tokens.count - 1))
        return tokens.joined(separator: lang == "ja" ? "" : " ")
    }

    private static func shortExplanation(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 72 { return trimmed }
        let idx = trimmed.index(trimmed.startIndex, offsetBy: 72)
        return String(trimmed[..<idx]) + "…"
    }

    private static func headword(_ word: String) -> String {
        guard let paren = word.firstIndex(of: "(") else {
            return word.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return String(word[..<paren]).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func strideChunks(_ text: String, size: Int) -> [String] {
        let chars = Array(text)
        guard !chars.isEmpty else { return [] }
        var result: [String] = []
        var i = 0
        while i < chars.count {
            let end = min(i + size, chars.count)
            result.append(String(chars[i..<end]))
            i = end
        }
        return result
    }
}
