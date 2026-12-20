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

    static func isBeginnerLevel(week: CourseWeek, unitIndex: Int) -> Bool {
        unitIndex <= 1 || week.week == 1 || ExamScoreMapper.cefrBase(from: week.level) == "A1" && week.week <= 2
    }

    static func drills(for node: LessonNode, week: CourseWeek, course: LanguageCourse, recentPercent: Int = 0) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let pack = LevelExerciseBank.pack(for: course, week: week)
        switch node.kind {
        case .words:
            return wordDrills(week: week, lang: lang, pack: pack, unitIndex: node.unitIndex, recentPercent: recentPercent)
        case .phrases:
            return phraseDrills(week: week, lang: lang, pack: pack, unitIndex: node.unitIndex, recentPercent: recentPercent)
        case .grammar:
            return grammarDrills(week: week, lang: lang)
        case .listenSpeak:
            return listenSpeakDrills(week: week, lang: lang)
        case .review, .checkpoint:
            return reviewDrills(week: week, lang: lang, pack: pack, hard: node.kind == .checkpoint, unitIndex: node.unitIndex, recentPercent: recentPercent)
        }
    }

    static func drills(
        from pieces: [LessonPiece],
        node: LessonNode,
        week: CourseWeek,
        course: LanguageCourse,
        recentPercent: Int
    ) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let beginner = isBeginnerLevel(week: week, unitIndex: node.unitIndex)
        var items: [DrillItem] = []
        for (idx, piece) in pieces.enumerated() {
            items.append(puzzleDrill(
                id: "ai-\(node.id)-\(idx)",
                piece: piece,
                week: week,
                lang: lang,
                beginner: beginner,
                preferMeaning: idx % 3 == 0 && piece.tokens.count == 1
            ))
        }
        let matchPairs = pieces.prefix(4).map { MatchPair(left: $0.target, right: $0.english) }
        if matchPairs.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-ai-match", pairs: Array(matchPairs)))
        }
        if let first = pieces.first {
            items.append(speakDrill(id: "\(node.id)-ai-speak", text: first.target, hint: first.english))
        }
        return Array(items.prefix(10))
    }

    static func practiceMix(course: LanguageCourse, completedWeeks: [CourseWeek]) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let weeks = completedWeeks.isEmpty ? Array(course.weeks.prefix(1)) : completedWeeks
        var items: [DrillItem] = []
        for week in weeks.suffix(3) {
            let pack = LevelExerciseBank.pack(for: course, week: week)
            items.append(contentsOf: wordDrills(week: week, lang: lang, pack: pack, unitIndex: week.week, recentPercent: 0).prefix(2))
            items.append(contentsOf: phraseDrills(week: week, lang: lang, pack: pack, unitIndex: week.week, recentPercent: 0).prefix(2))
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

    private static func wordDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, unitIndex: Int, recentPercent: Int) -> [DrillItem] {
        let beginner = isBeginnerLevel(week: week, unitIndex: unitIndex)
        let vocab = (week.vocabulary.isEmpty ? pack.words : week.vocabulary).shuffled()
        var pieces = vocab.map { piece(from: $0, lang: lang, beginner: beginner) }
        if beginner {
            pieces.append(contentsOf: shortSentencePieces(week: week, pack: pack, lang: lang))
        }
        pieces = balancedPieces(pieces, recentPercent: recentPercent, beginner: beginner)
        var session: [DrillItem] = []
        for (idx, piece) in pieces.enumerated() {
            session.append(puzzleDrill(
                id: "w\(week.week)-p-\(idx)",
                piece: piece,
                week: week,
                lang: lang,
                beginner: beginner,
                preferMeaning: piece.tokens.count == 1 && idx % 2 == 0
            ))
        }
        session = Array(session.prefix(8))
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

    private static func phraseDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, unitIndex: Int, recentPercent: Int) -> [DrillItem] {
        let beginner = isBeginnerLevel(week: week, unitIndex: unitIndex)
        var items: [DrillItem] = []
        let sentences = (week.dialogue.isEmpty
            ? pack.sentences.map { DialogueLine(speaker: "A", line: $0.target, translation: $0.english) }
            : week.dialogue).shuffled()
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
            var tiles = tokens(for: line.line, languageCode: lang)
            if beginner && tiles.count > 2 {
                tiles = []
            }
            if tiles.count >= 1 {
                let answer = tiles.joined(separator: lang == "ja" ? "" : " ")
                items.append(DrillItem(
                    id: "w\(week.week)-bank-\(idx)",
                    kind: .wordBank,
                    prompt: line.translation,
                    hint: "Build the sentence",
                    speakText: beginner ? answer : line.line,
                    options: [],
                    answer: answer,
                    tiles: bankTiles(answer: tiles, pool: week.vocabulary.flatMap { tokens(for: $0.word, languageCode: lang) }, lang: lang),
                    pairs: [],
                    compareLeft: "",
                    compareRight: "",
                    explanation: answer
                ))
            }
            items.append(speakDrill(id: "w\(week.week)-speak-line-\(idx)", text: line.line, hint: line.translation))
        }
        let matchSource = week.vocabulary.count >= 2 ? week.vocabulary : pack.words
        if matchSource.count >= 2 {
            items.insert(matchDrill(id: "w\(week.week)-phrase-match", pairs: Array(matchSource.shuffled().prefix(4)).map { MatchPair(left: $0.word, right: $0.translation) }), at: 0)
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

    private static func reviewDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, hard: Bool, unitIndex: Int, recentPercent: Int) -> [DrillItem] {
        var items = wordDrills(week: week, lang: lang, pack: pack, unitIndex: unitIndex, recentPercent: recentPercent)
        items.append(contentsOf: phraseDrills(week: week, lang: lang, pack: pack, unitIndex: unitIndex, recentPercent: recentPercent))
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

    private static func piece(from item: VocabItem, lang: String, beginner: Bool) -> LessonPiece {
        var tokens = tokens(for: item.word, languageCode: lang)
        if tokens.isEmpty { tokens = [item.word] }
        if beginner { tokens = Array(tokens.prefix(2)) }
        let target = tokens.joined(separator: lang == "ja" ? "" : " ")
        return LessonPiece(target: target, english: item.translation, tokens: tokens)
    }

    private static func shortSentencePieces(week: CourseWeek, pack: LevelExercisePack, lang: String) -> [LessonPiece] {
        let lines = week.dialogue.isEmpty
            ? pack.sentences.map { DialogueLine(speaker: "A", line: $0.target, translation: $0.english) }
            : week.dialogue
        var pieces: [LessonPiece] = []
        for line in lines.shuffled() {
            let tokens = tokens(for: line.line, languageCode: lang)
            guard (1...2).contains(tokens.count) else { continue }
            pieces.append(LessonPiece(
                target: tokens.joined(separator: lang == "ja" ? "" : " "),
                english: line.translation,
                tokens: tokens
            ))
        }
        return pieces
    }

    private static func balancedPieces(_ pieces: [LessonPiece], recentPercent: Int, beginner: Bool) -> [LessonPiece] {
        let unique = Dictionary(grouping: pieces, by: { $0.target.lowercased() }).compactMap(\.value.first).shuffled()
        guard beginner else { return Array(unique.prefix(8)) }
        let ones = unique.filter { $0.tokens.count <= 1 }
        let twos = unique.filter { $0.tokens.count >= 2 }
        let twoCount = recentPercent >= 90 ? 5 : (recentPercent > 0 && recentPercent < 70 ? 2 : 4)
        var mixed = Array(twos.prefix(twoCount)) + Array(ones.prefix(max(8 - twoCount, 2)))
        if mixed.filter({ $0.tokens.count >= 2 }).isEmpty, let extra = twos.first {
            mixed.append(extra)
        }
        if mixed.filter({ $0.tokens.count <= 1 }).isEmpty, let extra = ones.first {
            mixed.append(extra)
        }
        return Array(mixed.shuffled().prefix(8))
    }

    private static func puzzleDrill(
        id: String,
        piece: LessonPiece,
        week: CourseWeek,
        lang: String,
        beginner: Bool,
        preferMeaning: Bool
    ) -> DrillItem {
        if preferMeaning {
            let pool = week.vocabulary.map(\.translation)
            return DrillItem(
                id: id,
                kind: .selectMeaning,
                prompt: piece.target,
                hint: "Choose the meaning",
                speakText: piece.target,
                options: distractors(correct: piece.english, pool: pool, count: 3),
                answer: piece.english,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(piece.target) means \(piece.english)."
            )
        }
        let pool = week.vocabulary.flatMap { tokens(for: $0.word, languageCode: lang) }
        return DrillItem(
            id: id,
            kind: .wordBank,
            prompt: piece.english,
            hint: "Build the answer",
            speakText: piece.target,
            options: [],
            answer: piece.target,
            tiles: bankTiles(answer: piece.tokens, pool: pool, lang: lang),
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: "\(piece.english) → \(piece.target)"
        )
    }

    private static func bankTiles(answer: [String], pool: [String], lang: String) -> [String] {
        var tiles = answer
        for item in pool.shuffled() where tiles.count < answer.count + 2 {
            if !tiles.contains(where: { $0.localizedCaseInsensitiveCompare(item) == .orderedSame }) {
                tiles.append(item)
            }
        }
        return tiles.shuffled()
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
