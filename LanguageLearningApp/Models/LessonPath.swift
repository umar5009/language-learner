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
        PracticePathCatalog.practices(for: course.id).enumerated().compactMap { index, practice in
            guard let week = course.weeks.first(where: { $0.week == practice.weekNumber }) else { return nil }
            let unitIndex = index + 1
            let ageBand = UserProfileStore.shared.ageBand
            let nodes: [LessonNode] = [
                node(week: week, unit: unitIndex, kind: .words, title: pointTitle(kind: .words, unitIndex: unitIndex, ageBand: ageBand), subtitle: week.vocabulary.prefix(3).map(\.word).joined(separator: " · ")),
                node(week: week, unit: unitIndex, kind: .phrases, title: pointTitle(kind: .phrases, unitIndex: unitIndex, ageBand: ageBand), subtitle: week.dialogue.first?.line ?? week.title),
                node(week: week, unit: unitIndex, kind: .grammar, title: pointTitle(kind: .grammar, unitIndex: unitIndex, ageBand: ageBand), subtitle: week.grammar.title),
                node(week: week, unit: unitIndex, kind: .listenSpeak, title: pointTitle(kind: .listenSpeak, unitIndex: unitIndex, ageBand: ageBand), subtitle: "Hear it, then say it"),
                node(week: week, unit: unitIndex, kind: .review, title: pointTitle(kind: .review, unitIndex: unitIndex, ageBand: ageBand), subtitle: "Mix of this unit"),
                node(week: week, unit: unitIndex, kind: .checkpoint, title: "Practice test", subtitle: "Listen, speak, write, and boxes")
            ]
            return LessonUnit(
                id: "u\(week.week)",
                index: unitIndex,
                weekNumber: week.week,
                level: practice.level,
                title: practice.title,
                focus: practice.subtitle,
                nodes: nodes
            )
        }
    }

    static func pointTitle(kind: LessonNodeKind, unitIndex: Int, ageBand: String) -> String {
        switch CourseStartCatalog.band(unitIndex: unitIndex, ageBand: ageBand) {
        case .alphabet:
            switch kind {
            case .words: return "Letters"
            case .phrases: return "Upper & lower"
            case .grammar: return "Letter names"
            case .listenSpeak: return "Hear & say"
            case .review: return "Letter review"
            case .checkpoint: return "Module test"
            }
        case .words:
            switch kind {
            case .words: return "Words"
            case .phrases: return "Short lines"
            case .grammar: return "Word order"
            case .listenSpeak: return "Say words"
            case .review: return "Word review"
            case .checkpoint: return "Module test"
            }
        case .shortPhrase, .sentence, .paragraph:
            switch kind {
            case .words: return "Words"
            case .phrases: return "Phrases"
            case .grammar: return "Grammar"
            case .listenSpeak: return "Listen & speak"
            case .review: return "Unit review"
            case .checkpoint: return "Module test"
            }
        }
    }

    static func orderedNodeIds(for course: LanguageCourse) -> [String] {
        units(for: course).flatMap { $0.nodes.map(\.id) }
    }

    static func week(for node: LessonNode, in course: LanguageCourse) -> CourseWeek? {
        course.weeks.first { $0.week == node.weekNumber }
    }

    static func isBeginnerLevel(week: CourseWeek, unitIndex: Int) -> Bool {
        unitIndex <= 1 || week.week == 1 || ExamScoreMapper.cefrBase(from: week.level) == "A0" || (ExamScoreMapper.cefrBase(from: week.level) == "A1" && week.week <= 2)
    }

    static func stageBoxLimit(week: CourseWeek, unitIndex: Int) -> Int {
        if isBeginnerLevel(week: week, unitIndex: unitIndex) { return 2 }
        if unitIndex <= 3 { return 4 }
        return 8
    }

    static func boxCount(for answer: String, course: LanguageCourse, week: CourseWeek, unitIndex: Int) -> Int {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let count = tokens(for: answer, languageCode: lang).count
        return min(max(count, 1), stageBoxLimit(week: week, unitIndex: unitIndex))
    }

    static func drills(for node: LessonNode, week: CourseWeek, course: LanguageCourse, recentPercent: Int = 0) -> [DrillItem] {
        let band = CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: UserProfileStore.shared.ageBand)
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        var items = baseDrills(for: node, week: week, course: course, recentPercent: recentPercent)
        items.append(contentsOf: stagedProduction(for: node, week: week, lang: lang, band: band, existing: items))
        let fitted = fitProduction(items, band: band, lang: lang)
        return fitted.isEmpty ? fitProduction(baseDrills(for: node, week: week, course: course, recentPercent: recentPercent), band: band, lang: lang) : fitted
    }

    static func cityNode(for unit: LessonUnit, cityName: String) -> LessonNode {
        let scored = unit.nodes.last
        return LessonNode(
            id: scored?.id ?? "w\(unit.weekNumber)-checkpoint",
            unitIndex: unit.index,
            weekNumber: unit.weekNumber,
            kind: .checkpoint,
            title: cityName,
            subtitle: unit.level
        )
    }

    static func lessonTestDrills(week: CourseWeek, course: LanguageCourse, unitIndex: Int, node: LessonNode) -> [DrillItem] {
        let practiceIndex = PracticePathCatalog.index(forWeek: week.week, courseId: course.id).map { $0 + 1 } ?? unitIndex
        let testNode = LessonNode(
            id: "\(node.id)-lesson-test",
            unitIndex: practiceIndex,
            weekNumber: week.week,
            kind: .checkpoint,
            title: "Lesson test",
            subtitle: "Listen, speak, write, and choose"
        )
        let items = moduleTestDrills(week: week, course: course, node: testNode)
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let band = CourseStartCatalog.band(unitIndex: practiceIndex, ageBand: UserProfileStore.shared.ageBand)
        return fitProduction(items, band: band, lang: lang)
    }

    static func blockTestDrills(course: LanguageCourse, test: BlockSkillTest) -> [DrillItem] {
        var items: [DrillItem] = []
        for practice in test.practices {
            guard let week = course.weeks.first(where: { $0.week == practice.weekNumber }) else { continue }
            let unitIndex = (PracticePathCatalog.index(forWeek: practice.weekNumber, courseId: course.id) ?? 0) + 1
            let node = LessonNode(
                id: "\(test.nodeId)-w\(practice.weekNumber)",
                unitIndex: unitIndex,
                weekNumber: practice.weekNumber,
                kind: .checkpoint,
                title: test.title,
                subtitle: practice.title
            )
            items.append(contentsOf: lessonTestDrills(week: week, course: course, unitIndex: unitIndex, node: node).prefix(3))
        }
        return Array(items.prefix(9))
    }

    /// One city lesson: this city's level only, with each target used once.
    static func cityDrills(week: CourseWeek, course: LanguageCourse, unitIndex: Int, node: LessonNode) -> [DrillItem] {
        let practiceIndex = PracticePathCatalog.index(forWeek: week.week, courseId: course.id).map { $0 + 1 } ?? unitIndex
        let band = CourseStartCatalog.band(unitIndex: practiceIndex, ageBand: UserProfileStore.shared.ageBand)
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let raw: [DrillItem]
        switch band {
        case .alphabet:
            raw = alphabetCityLesson(course: course, node: node)
        case .words:
            raw = wordsCityLesson(week: week, course: course, node: node, lang: lang)
        case .shortPhrase:
            raw = linesCityLesson(week: week, course: course, node: node, lang: lang, maxTokens: 4, includeGrammar: false)
        case .sentence:
            raw = linesCityLesson(week: week, course: course, node: node, lang: lang, maxTokens: 8, includeGrammar: true)
        case .paragraph:
            raw = linesCityLesson(week: week, course: course, node: node, lang: lang, maxTokens: 16, includeGrammar: true)
        }
        let fitted = fitProduction(uniqueCityDrills(raw), band: band, lang: lang)
        return Array(fitted.prefix(10))
    }

    private static func uniqueCityDrills(_ items: [DrillItem]) -> [DrillItem] {
        var seen = Set<String>()
        var unique: [DrillItem] = []
        for item in items {
            if item.kind == .matchPairs {
                let key = "match|" + item.pairs.map { $0.left.lowercased() }.joined(separator: "|")
                guard seen.insert(key).inserted else { continue }
                unique.append(item)
                continue
            }
            let rawTarget: String
            switch item.kind {
            case .selectMeaning, .listenSelect:
                rawTarget = item.speakText.isEmpty ? item.prompt : item.speakText
            default:
                rawTarget = item.answer
            }
            let target = rawTarget.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !target.isEmpty, seen.insert(target).inserted else { continue }
            unique.append(item)
        }
        return unique
    }

    private static func alphabetCityLesson(course: LanguageCourse, node: LessonNode) -> [DrillItem] {
        let nativeLanguage = UserProfileStore.shared.uiLanguageCode
        let pairs = CourseStartCatalog.letterPairs(learningCourseId: course.id, nativeLanguage: nativeLanguage)
        let nativePool = CourseStartCatalog.glyphs(forLanguage: nativeLanguage).map(\.form)
        let learnPool = pairs.map(\.learnForm)
        var items: [DrillItem] = []
        for (idx, pair) in pairs.prefix(4).enumerated() {
            items.append(letterDrill(
                id: "\(node.id)-city-letter-\(idx)",
                kind: .listenSelect,
                prompt: pair.learnForm,
                hint: "Listen, then choose",
                speakText: pair.learnSpoken,
                answer: pair.nativeForm,
                pool: nativePool,
                explanation: "\(pair.learnForm) matches \(pair.nativeForm)."
            ))
        }
        let matchPairs = Array(pairs.dropFirst(4).prefix(4)).map { MatchPair(left: $0.learnForm, right: $0.nativeForm) }
        if matchPairs.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-city-letter-match", pairs: matchPairs))
        }
        for (idx, pair) in pairs.dropFirst(8).prefix(2).enumerated() {
            items.append(speakDrill(id: "\(node.id)-city-letter-speak-\(idx)", text: pair.learnSpoken, hint: "Say the letter name", prompt: pair.learnForm))
        }
        if let pair = pairs.dropFirst(10).first {
            items.append(writeDrill(id: "\(node.id)-city-letter-write", prompt: "Type the letter you hear", answer: pair.learnUpper))
        }
        if let pair = pairs.dropFirst(11).first {
            items.append(letterDrill(
                id: "\(node.id)-city-letter-case",
                kind: .selectWord,
                prompt: pair.learnUpper,
                hint: "Choose the lowercase letter",
                speakText: pair.learnSpoken,
                answer: pair.learnLower,
                pool: pairs.map(\.learnLower),
                explanation: "\(pair.learnUpper) and \(pair.learnLower) are the same letter."
            ))
        } else if let pair = pairs.first {
            items.append(letterDrill(
                id: "\(node.id)-city-letter-native",
                kind: .selectMeaning,
                prompt: pair.nativeForm,
                hint: "Choose the matching letter",
                speakText: pair.learnSpoken,
                answer: pair.learnForm,
                pool: learnPool,
                explanation: "\(pair.nativeForm) matches \(pair.learnForm)."
            ))
        }
        return items
    }

    private static func wordsCityLesson(week: CourseWeek, course: LanguageCourse, node: LessonNode, lang: String) -> [DrillItem] {
        let words = uniqueWeekWords(week)
        var unused = words
        var items: [DrillItem] = []
        let meanings = words.map(\.translation)
        for idx in 0..<min(2, unused.count) {
            let item = unused.removeFirst()
            items.append(DrillItem(
                id: "\(node.id)-city-word-\(idx)",
                kind: .selectMeaning,
                prompt: item.word,
                hint: "Choose the meaning",
                speakText: item.word,
                options: distractors(correct: item.translation, pool: meanings, count: 3),
                answer: item.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.word) means \(item.translation)."
            ))
        }
        let matchWords = Array(unused.prefix(4))
        unused.removeFirst(min(4, unused.count))
        if matchWords.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-city-word-match", pairs: matchWords.map { MatchPair(left: $0.word, right: $0.translation) }))
        }
        if let item = unused.first {
            unused.removeFirst()
            items.append(DrillItem(
                id: "\(node.id)-city-word-listen",
                kind: .listenSelect,
                prompt: item.word,
                hint: "Listen, then choose the meaning",
                speakText: item.word,
                options: distractors(correct: item.translation, pool: meanings, count: 3),
                answer: item.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.word) means \(item.translation)."
            ))
        }
        if let item = unused.first(where: { tokens(for: $0.word, languageCode: lang).count <= 1 }) ?? unused.first {
            unused.removeAll { $0.word.localizedCaseInsensitiveCompare(item.word) == .orderedSame }
            items.append(speakDrill(id: "\(node.id)-city-word-speak", text: item.word, hint: item.translation))
        }
        if let item = unused.first(where: { tokens(for: $0.word, languageCode: lang).count <= 1 }) ?? unused.first {
            items.append(writeDrill(id: "\(node.id)-city-word-write", prompt: item.translation, answer: item.word))
        }
        return items
    }

    private static func linesCityLesson(
        week: CourseWeek,
        course: LanguageCourse,
        node: LessonNode,
        lang: String,
        maxTokens: Int,
        includeGrammar: Bool
    ) -> [DrillItem] {
        let lines = cityLines(week: week, lang: lang).filter {
            let count = tokens(for: $0.line, languageCode: lang).count
            return count >= 1 && count <= maxTokens
        }
        let usable = lines.isEmpty ? cityLines(week: week, lang: lang) : lines
        var unusedLines = usable
        var items: [DrillItem] = []
        let translations = usable.map(\.translation) + week.vocabulary.map(\.translation)
        for idx in 0..<min(2, unusedLines.count) {
            let line = unusedLines.removeFirst()
            items.append(DrillItem(
                id: "\(node.id)-city-line-listen-\(idx)",
                kind: .listenSelect,
                prompt: line.line,
                hint: "Listen, then choose the meaning",
                speakText: line.line,
                options: distractors(correct: line.translation, pool: translations, count: 3),
                answer: line.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(line.line) = \(line.translation)"
            ))
        }
        if let line = unusedLines.first(where: {
            let count = tokens(for: $0.line, languageCode: lang).count
            return count >= 2 && count <= min(maxTokens, stageBoxLimit(week: week, unitIndex: node.unitIndex) == 2 ? 4 : maxTokens)
        }) ?? unusedLines.first {
            unusedLines.removeAll { $0.line.localizedCaseInsensitiveCompare(line.line) == .orderedSame }
            var tiles = tokens(for: line.line, languageCode: lang)
            if tiles.count > maxTokens { tiles = Array(tiles.prefix(maxTokens)) }
            if tiles.count >= 1 {
                let answer = tiles.joined(separator: lang == "ja" ? "" : " ")
                items.append(DrillItem(
                    id: "\(node.id)-city-line-bank",
                    kind: .wordBank,
                    prompt: line.translation,
                    hint: "Build the answer",
                    speakText: answer,
                    options: [],
                    answer: answer,
                    tiles: bankTiles(answer: tiles, pool: week.vocabulary.flatMap { tokens(for: $0.word, languageCode: lang) } + usable.flatMap { tokens(for: $0.line, languageCode: lang) }, lang: lang),
                    pairs: [],
                    compareLeft: "",
                    compareRight: "",
                    explanation: answer
                ))
            }
        }
        let matchWords = Array(uniqueWeekWords(week).prefix(4))
        if matchWords.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-city-line-match", pairs: matchWords.map { MatchPair(left: $0.word, right: $0.translation) }))
        }
        if includeGrammar {
            let example = week.grammar.example.trimmingCharacters(in: .whitespacesAndNewlines)
            let exampleTokens = tokens(for: example, languageCode: lang)
            if exampleTokens.count >= 2, exampleTokens.count <= maxTokens {
                let wrong = scrambleGrammar(example, lang: lang)
                if wrong != example {
                    items.append(DrillItem(
                        id: "\(node.id)-city-grammar",
                        kind: .compare,
                        prompt: "Which sentence is correct?",
                        hint: week.grammar.title,
                        speakText: example,
                        options: [],
                        answer: example,
                        tiles: [],
                        pairs: [],
                        compareLeft: example,
                        compareRight: wrong,
                        explanation: week.grammar.explanation
                    ))
                }
            }
        }
        if let line = unusedLines.first {
            unusedLines.removeFirst()
            items.append(speakDrill(id: "\(node.id)-city-line-speak", text: line.line, hint: line.translation))
        }
        if let line = unusedLines.first {
            items.append(writeDrill(id: "\(node.id)-city-line-write", prompt: line.translation, answer: line.line))
        } else if let word = uniqueWeekWords(week).last {
            items.append(writeDrill(id: "\(node.id)-city-word-write", prompt: word.translation, answer: word.word))
        }
        return items
    }

    private static func uniqueWeekWords(_ week: CourseWeek) -> [VocabItem] {
        var seen = Set<String>()
        return week.vocabulary.filter { item in
            let key = item.word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return !key.isEmpty && seen.insert(key).inserted
        }
    }

    /// Early modules ask for letters and single words. Phrases, sentences, and longer writing come later.
    private static func productionLimit(for band: CourseBand) -> Int {
        switch band {
        case .alphabet, .words: return 1
        case .shortPhrase: return 4
        case .sentence: return 8
        case .paragraph: return 16
        }
    }

    private static func fitProduction(_ items: [DrillItem], band: CourseBand, lang: String) -> [DrillItem] {
        let limit = productionLimit(for: band)
        return items.filter { item in
            guard item.kind == .speak || item.kind == .typeListen else { return true }
            let text = item.kind == .speak ? (item.speakText.isEmpty ? item.answer : item.speakText) : item.answer
            return tokens(for: text, languageCode: lang).count <= limit
        }
    }

    private static func stagedProduction(
        for node: LessonNode,
        week: CourseWeek,
        lang: String,
        band: CourseBand,
        existing: [DrillItem]
    ) -> [DrillItem] {
        let limit = productionLimit(for: band)
        let lines = cityLines(week: week, lang: lang).filter { tokens(for: $0.line, languageCode: lang).count <= limit }
        var extra: [DrillItem] = []

        func alreadyHas(_ kind: DrillKind, text: String) -> Bool {
            existing.contains { $0.kind == kind && $0.answer.localizedCaseInsensitiveCompare(text) == .orderedSame }
        }

        switch band {
        case .alphabet:
            break
        case .words:
            if node.kind == .listenSpeak || node.kind == .review,
               let word = week.vocabulary.first,
               !alreadyHas(.typeListen, text: word.word) {
                extra.append(writeDrill(id: "\(node.id)-write-word", prompt: word.translation, answer: word.word))
            }
        case .shortPhrase:
            guard node.kind == .phrases || node.kind == .listenSpeak || node.kind == .review else { break }
            if let line = lines.first(where: { tokens(for: $0.line, languageCode: lang).count >= 2 }) ?? lines.first {
                if node.kind == .listenSpeak, !alreadyHas(.speak, text: line.line) {
                    extra.append(speakDrill(id: "\(node.id)-say-phrase", text: line.line, hint: line.translation))
                } else if !alreadyHas(.typeListen, text: line.line) {
                    extra.append(writeDrill(id: "\(node.id)-write-phrase", prompt: line.translation, answer: line.line))
                }
            }
        case .sentence, .paragraph:
            switch node.kind {
            case .words, .checkpoint:
                break
            case .phrases:
                if let line = lines.first(where: { tokens(for: $0.line, languageCode: lang).count >= 2 }) ?? lines.first,
                   !alreadyHas(.typeListen, text: line.line) {
                    extra.append(writeDrill(id: "\(node.id)-write-sentence", prompt: line.translation, answer: line.line))
                }
            case .grammar:
                let example = week.grammar.example.trimmingCharacters(in: .whitespacesAndNewlines)
                if tokens(for: example, languageCode: lang).count >= 2,
                   tokens(for: example, languageCode: lang).count <= limit,
                   !alreadyHas(.typeListen, text: example) {
                    extra.append(writeDrill(id: "\(node.id)-write-rule", prompt: week.grammar.title, answer: example))
                }
            case .listenSpeak:
                if let line = lines.dropFirst().first ?? lines.first, !alreadyHas(.speak, text: line.line) {
                    extra.append(speakDrill(id: "\(node.id)-say-sentence", text: line.line, hint: line.translation))
                }
            case .review:
                if let line = lines.last {
                    if !alreadyHas(.speak, text: line.line) {
                        extra.append(speakDrill(id: "\(node.id)-review-say", text: line.line, hint: line.translation))
                    }
                    if !alreadyHas(.typeListen, text: line.line) {
                        extra.append(writeDrill(id: "\(node.id)-review-write", prompt: line.translation, answer: line.line))
                    }
                }
            }
        }
        return extra
    }

    private static func cityLines(week: CourseWeek, lang: String) -> [DialogueLine] {
        let source: [DialogueLine]
        if week.dialogue.isEmpty {
            source = week.vocabulary.map {
                DialogueLine(speaker: "A", line: $0.example.isEmpty ? $0.word : $0.example, translation: $0.translation)
            }
        } else {
            source = week.dialogue
        }
        var seen = Set<String>()
        return source.filter { line in
            let key = line.line.lowercased()
            guard !seen.contains(key) else { return false }
            seen.insert(key)
            return !line.line.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        .sorted { tokens(for: $0.line, languageCode: lang).count < tokens(for: $1.line, languageCode: lang).count }
    }

    private static func baseDrills(for node: LessonNode, week: CourseWeek, course: LanguageCourse, recentPercent: Int) -> [DrillItem] {
        if node.kind == .checkpoint {
            return moduleTestDrills(week: week, course: course, node: node)
        }
        let band = CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: UserProfileStore.shared.ageBand)
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let pack = LevelExerciseBank.pack(for: course, week: week)
        switch node.kind {
        case .words:
            switch band {
            case .alphabet:
                return alphabetDrills(course: course, node: node)
            case .words:
                return firstWordDrills(course: course, week: week, node: node)
            case .shortPhrase, .sentence, .paragraph:
                return wordDrills(week: week, lang: lang, pack: pack, course: course, unitIndex: node.unitIndex, recentPercent: recentPercent)
            }
        case .phrases:
            switch band {
            case .alphabet:
                return alphabetPhraseDrills(course: course, node: node)
            case .words:
                return firstPhraseDrills(course: course, week: week, node: node)
            case .shortPhrase:
                return shortPhraseDrills(week: week, course: course, node: node, recentPercent: recentPercent)
            case .sentence, .paragraph:
                return phraseDrills(week: week, lang: lang, pack: pack, course: course, unitIndex: node.unitIndex, recentPercent: recentPercent)
            }
        case .grammar:
            if band == .alphabet {
                return alphabetGrammarDrills(course: course, week: week, node: node)
            }
            return grammarDrills(week: week, lang: lang, course: course)
        case .listenSpeak:
            switch band {
            case .alphabet:
                return alphabetListenSpeakDrills(course: course, node: node)
            case .words:
                return firstWordListenSpeakDrills(course: course, week: week, node: node)
            case .shortPhrase, .sentence, .paragraph:
                return listenSpeakDrills(week: week, lang: lang, course: course)
            }
        case .review:
            return stageReviewDrills(week: week, course: course, node: node, recentPercent: recentPercent)
        case .checkpoint:
            return moduleTestDrills(week: week, course: course, node: node)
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
        return balancedStageSession(items, week: week, course: course, node: node, limit: 10)
    }

    static func practiceMix(course: LanguageCourse, completedWeeks: [CourseWeek]) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let weeks = completedWeeks.isEmpty ? Array(course.weeks.prefix(1)) : completedWeeks
        var items: [DrillItem] = []
        for week in weeks.suffix(3) {
            let pack = LevelExerciseBank.pack(for: course, week: week)
            items.append(contentsOf: wordDrills(week: week, lang: lang, pack: pack, course: course, unitIndex: week.week, recentPercent: 0).prefix(2))
            items.append(contentsOf: phraseDrills(week: week, lang: lang, pack: pack, course: course, unitIndex: week.week, recentPercent: 0).prefix(2))
            items.append(contentsOf: listenSpeakDrills(week: week, lang: lang, course: course).prefix(2))
        }
        return Array(items.shuffled().prefix(10))
    }

    static func placementDrills(for course: LanguageCourse) -> [DrillItem] {
        let sampleWeeks = course.id == "swedish" ? [2, 12, 22, 32, 42, 52, 62] : [2, 5, 7, 9, 10, 11]
        let weeks = sampleWeeks.compactMap { number in course.weeks.first { $0.week == number } }
        let source = weeks.isEmpty ? Array(course.weeks.prefix(3)) : weeks
        var items: [DrillItem] = []
        for week in source {
            let node = LessonNode(
                id: "place-\(week.week)",
                unitIndex: week.week,
                weekNumber: week.week,
                kind: .checkpoint,
                title: "Module test",
                subtitle: ""
            )
            items.append(contentsOf: moduleTestDrills(week: week, course: course, node: node).prefix(2))
        }
        return Array(items.prefix(12))
    }

    private static func moduleTestDrills(week: CourseWeek, course: LanguageCourse, node: LessonNode) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let band = CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: UserProfileStore.shared.ageBand)
        var items: [DrillItem] = []

        if band == .alphabet {
            let nativeLanguage = UserProfileStore.shared.uiLanguageCode
            let pairs = CourseStartCatalog.letterPairs(learningCourseId: course.id, nativeLanguage: nativeLanguage)
            let nativePool = CourseStartCatalog.glyphs(forLanguage: nativeLanguage).map(\.form)
            for (idx, pair) in pairs.prefix(2).enumerated() {
                items.append(letterDrill(
                    id: "\(node.id)-listen-\(idx)",
                    kind: .listenSelect,
                    prompt: pair.learnForm,
                    hint: "Listen, then choose",
                    speakText: pair.learnSpoken,
                    answer: pair.nativeForm,
                    pool: nativePool,
                    explanation: "\(pair.learnForm) matches \(pair.nativeForm)."
                ))
            }
            if let pair = pairs.first {
                items.append(speakDrill(id: "\(node.id)-speak", text: pair.learnSpoken, hint: "Say the letter name", prompt: pair.learnForm))
                items.append(writeDrill(id: "\(node.id)-write", prompt: "Type the letter you hear", answer: pair.learnUpper))
                items.append(letterDrill(
                    id: "\(node.id)-box",
                    kind: .selectWord,
                    prompt: pair.nativeForm,
                    hint: "Choose the matching letter",
                    speakText: pair.learnSpoken,
                    answer: pair.learnForm,
                    pool: pairs.map(\.learnForm),
                    explanation: "\(pair.nativeForm) matches \(pair.learnForm)."
                ))
            }
            return items
        }

        let listenLines = week.dialogue.isEmpty
            ? week.vocabulary.prefix(2).map { DialogueLine(speaker: "A", line: $0.word, translation: $0.translation) }
            : Array(week.dialogue.prefix(2))
        for (idx, line) in listenLines.enumerated() {
            items.append(DrillItem(
                id: "\(node.id)-listen-\(idx)",
                kind: .listenSelect,
                prompt: line.line,
                hint: "Listen, then choose",
                speakText: line.line,
                options: distractors(correct: line.translation, pool: week.dialogue.map(\.translation) + week.vocabulary.map(\.translation), count: 3),
                answer: line.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(line.line) = \(line.translation)"
            ))
        }

        let speakText: String
        let speakHint: String
        let writePrompt: String
        let writeAnswer: String
        if band == .words {
            let word = week.vocabulary.first
            speakText = word?.word ?? week.title
            speakHint = word?.translation ?? "Say this word"
            writePrompt = word?.translation ?? "Write the word"
            writeAnswer = word?.word ?? week.title
        } else {
            speakText = week.dialogue.first?.line ?? week.grammar.example
            speakHint = week.dialogue.first?.translation ?? "Say this sentence"
            writePrompt = week.dialogue.dropFirst().first?.translation ?? week.dialogue.first?.translation ?? "Write this sentence"
            writeAnswer = week.dialogue.dropFirst().first?.line ?? week.dialogue.first?.line ?? week.grammar.example
        }
        items.append(speakDrill(id: "\(node.id)-speak-1", text: speakText, hint: speakHint))
        if band != .words, let second = week.dialogue.dropFirst().first {
            items.append(speakDrill(id: "\(node.id)-speak-2", text: second.line, hint: second.translation))
        }
        items.append(writeDrill(id: "\(node.id)-write", prompt: writePrompt, answer: writeAnswer))

        let boxLimit = band == .words ? 1 : stageBoxLimit(week: week, unitIndex: node.unitIndex)
        let beginner = band == .words
        if let word = week.vocabulary.first(where: { tokens(for: $0.word, languageCode: lang).count <= boxLimit }) ?? week.vocabulary.first {
            items.append(puzzleDrill(
                id: "\(node.id)-box-1",
                piece: piece(from: word, lang: lang, beginner: beginner, boxLimit: boxLimit),
                week: week,
                lang: lang,
                beginner: beginner,
                preferMeaning: false
            ))
        }
        if band != .words, let line = week.dialogue.first {
            let lineTokens = Array(tokens(for: line.line, languageCode: lang).prefix(boxLimit))
            if !lineTokens.isEmpty {
                let target = lineTokens.joined(separator: lang == "ja" ? "" : " ")
                items.append(puzzleDrill(
                    id: "\(node.id)-box-2",
                    piece: LessonPiece(target: target, english: line.translation, tokens: lineTokens),
                    week: week,
                    lang: lang,
                    beginner: false,
                    preferMeaning: false
                ))
            }
        }
        return items
    }

    private static func alphabetDrills(course: LanguageCourse, node: LessonNode) -> [DrillItem] {
        let nativeLanguage = UserProfileStore.shared.uiLanguageCode
        let pairs = CourseStartCatalog.letterPairs(learningCourseId: course.id, nativeLanguage: nativeLanguage)
        let learnPool = pairs.map(\.learnForm)
        let nativePool = CourseStartCatalog.glyphs(forLanguage: nativeLanguage).map(\.form)
        var unique = pairs.filter { $0.hasNative && $0.nativeUpper.lowercased() != $0.pairKey }
        var shared = pairs.filter { $0.hasNative && $0.nativeUpper.lowercased() == $0.pairKey }
        unique.shuffle()
        shared.shuffle()
        let sample = Array(unique.prefix(1)) + Array(shared.prefix(4)) + Array(unique.dropFirst().prefix(1))
        var items: [DrillItem] = []
        for (idx, pair) in sample.enumerated() {
            let exactNative = pair.nativeUpper.lowercased() == pair.pairKey
            if !exactNative || idx % 2 == 0 {
                items.append(letterDrill(
                    id: "\(node.id)-letter-learn-\(idx)",
                    kind: .listenSelect,
                    prompt: pair.learnForm,
                    hint: "learning-letter",
                    speakText: pair.learnSpoken,
                    answer: pair.nativeForm,
                    pool: nativePool,
                    explanation: "\(pair.learnForm) matches \(pair.nativeForm)."
                ))
            } else {
                items.append(letterDrill(
                    id: "\(node.id)-letter-native-\(idx)",
                    kind: .selectMeaning,
                    prompt: pair.nativeForm,
                    hint: "native-letter",
                    speakText: pair.learnSpoken,
                    answer: pair.learnForm,
                    pool: learnPool,
                    explanation: "\(pair.nativeForm) matches \(pair.learnForm)."
                ))
            }
        }
        let matchSource = (shared + unique).prefix(4)
        let matchPairs = matchSource.map { pair in
            MatchPair(left: pair.learnForm, right: pair.nativeForm)
        }
        if matchPairs.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-letter-match", pairs: matchPairs))
        }
        return Array(items.prefix(8))
    }

    private static func letterDrill(
        id: String,
        kind: DrillKind,
        prompt: String,
        hint: String,
        speakText: String,
        answer: String,
        pool: [String],
        explanation: String
    ) -> DrillItem {
        DrillItem(
            id: id,
            kind: kind,
            prompt: prompt,
            hint: hint,
            speakText: speakText,
            options: distractors(correct: answer, pool: pool, count: 3),
            answer: answer,
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: explanation
        )
    }

    private static func alphabetPhraseDrills(course: LanguageCourse, node: LessonNode) -> [DrillItem] {
        let nativeLanguage = UserProfileStore.shared.uiLanguageCode
        let pairs = CourseStartCatalog.letterPairs(learningCourseId: course.id, nativeLanguage: nativeLanguage)
        var items: [DrillItem] = []
        for (idx, pair) in pairs.prefix(6).enumerated() {
            items.append(letterDrill(
                id: "\(node.id)-case-\(idx)",
                kind: .selectWord,
                prompt: pair.learnUpper,
                hint: "Choose the lowercase letter",
                speakText: pair.learnSpoken,
                answer: pair.learnLower,
                pool: pairs.map(\.learnLower),
                explanation: "\(pair.learnUpper) and \(pair.learnLower) are the same letter."
            ))
        }
        let matchPairs = pairs.prefix(4).map { MatchPair(left: $0.learnUpper, right: $0.learnLower) }
        if matchPairs.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-case-match", pairs: matchPairs))
        }
        return Array(items.prefix(8))
    }

    private static func alphabetGrammarDrills(course: LanguageCourse, week: CourseWeek, node: LessonNode) -> [DrillItem] {
        let nativeLanguage = UserProfileStore.shared.uiLanguageCode
        let pairs = CourseStartCatalog.letterPairs(learningCourseId: course.id, nativeLanguage: nativeLanguage)
        var items: [DrillItem] = []
        items.append(DrillItem(
            id: "\(node.id)-rule",
            kind: .selectMeaning,
            prompt: week.grammar.title,
            hint: "What does this lesson teach?",
            speakText: week.grammar.example,
            options: distractors(correct: "Each letter has a name and a sound", pool: [
                "Each letter has a name and a sound",
                "Letters are only used in long sentences",
                "The alphabet starts with the last letter",
                "Uppercase and lowercase are different languages"
            ], count: 3),
            answer: "Each letter has a name and a sound",
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: week.grammar.explanation
        ))
        for (idx, pair) in pairs.prefix(4).enumerated() {
            items.append(speakDrill(id: "\(node.id)-name-\(idx)", text: pair.learnSpoken, hint: "Say the letter name", prompt: pair.learnForm))
        }
        if let pair = pairs.first {
            items.append(writeDrill(id: "\(node.id)-write-letter", prompt: "Type the letter you hear", answer: pair.learnUpper))
        }
        return Array(items.prefix(8))
    }

    private static func alphabetListenSpeakDrills(course: LanguageCourse, node: LessonNode) -> [DrillItem] {
        let nativeLanguage = UserProfileStore.shared.uiLanguageCode
        let pairs = CourseStartCatalog.letterPairs(learningCourseId: course.id, nativeLanguage: nativeLanguage)
        let nativePool = CourseStartCatalog.glyphs(forLanguage: nativeLanguage).map(\.form)
        var items: [DrillItem] = []
        for (idx, pair) in pairs.prefix(3).enumerated() {
            items.append(letterDrill(
                id: "\(node.id)-listen-\(idx)",
                kind: .listenSelect,
                prompt: pair.learnForm,
                hint: "Listen, then choose",
                speakText: pair.learnSpoken,
                answer: pair.nativeForm,
                pool: nativePool,
                explanation: "\(pair.learnForm) matches \(pair.nativeForm)."
            ))
            items.append(speakDrill(id: "\(node.id)-speak-\(idx)", text: pair.learnSpoken, hint: "Say the letter name", prompt: pair.learnForm))
            items.append(writeDrill(id: "\(node.id)-write-\(idx)", prompt: "Type the letter you hear", answer: pair.learnUpper))
        }
        return Array(items.prefix(8))
    }

    private static func firstWordDrills(course: LanguageCourse, week: CourseWeek, node: LessonNode) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        var words: [(word: String, meaning: String)] = []
        for item in week.vocabulary {
            let clean = item.word.split(separator: "(").first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? item.word
            if tokens(for: clean, languageCode: lang).count <= 2,
               !words.contains(where: { $0.word.localizedCaseInsensitiveCompare(clean) == .orderedSame }) {
                words.append((clean, item.translation))
            }
        }
        if words.count < 6 {
            for item in CourseStartCatalog.firstWords(for: course.id) where tokens(for: item.word, languageCode: lang).count <= 1 {
                if !words.contains(where: { $0.word.localizedCaseInsensitiveCompare(item.word) == .orderedSame }) {
                    words.append(item)
                }
            }
        }
        let chosen = Array(words.prefix(8))
        let meanings = chosen.map(\.meaning)
        var items: [DrillItem] = []
        for (idx, item) in chosen.enumerated() {
            items.append(DrillItem(
                id: "\(node.id)-word-\(idx)",
                kind: .selectMeaning,
                prompt: item.word,
                hint: "Choose the meaning",
                speakText: item.word,
                options: distractors(correct: item.meaning, pool: meanings, count: 3),
                answer: item.meaning,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.word) means \(item.meaning)."
            ))
        }
        let pairs = chosen.prefix(4).map { MatchPair(left: $0.word, right: $0.meaning) }
        if pairs.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-word-match", pairs: Array(pairs)))
        }
        return Array(items.prefix(8))
    }

    private static func firstPhraseDrills(course: LanguageCourse, week: CourseWeek, node: LessonNode) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        var items: [DrillItem] = []
        let source = week.dialogue.isEmpty
            ? week.vocabulary.map { DialogueLine(speaker: "A", line: $0.example, translation: $0.translation) }
            : week.dialogue
        let lines = source.sorted {
            tokens(for: $0.line, languageCode: lang).count > tokens(for: $1.line, languageCode: lang).count
        }
        for (idx, line) in lines.enumerated() {
            let tiles = tokens(for: line.line, languageCode: lang)
            if (1...3).contains(tiles.count) {
                let answer = tiles.joined(separator: lang == "ja" ? "" : " ")
                items.append(DrillItem(
                    id: "\(node.id)-phrase-bank-\(idx)",
                    kind: .wordBank,
                    prompt: line.translation,
                    hint: "Build the phrase",
                    speakText: answer,
                    options: [],
                    answer: answer,
                    tiles: bankTiles(answer: tiles, pool: week.vocabulary.flatMap { tokens(for: $0.word, languageCode: lang) }, lang: lang),
                    pairs: [],
                    compareLeft: "",
                    compareRight: "",
                    explanation: answer
                ))
            }
            items.append(DrillItem(
                id: "\(node.id)-phrase-listen-\(idx)",
                kind: .listenSelect,
                prompt: line.line,
                hint: "Listen, then choose the meaning",
                speakText: line.line,
                options: distractors(correct: line.translation, pool: lines.map(\.translation) + week.vocabulary.map(\.translation), count: 3),
                answer: line.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(line.line) = \(line.translation)"
            ))
        }
        return Array(items.prefix(8))
    }

    private static func firstWordListenSpeakDrills(course: LanguageCourse, week: CourseWeek, node: LessonNode) -> [DrillItem] {
        var items: [DrillItem] = []
        let words = week.vocabulary.isEmpty
            ? CourseStartCatalog.firstWords(for: course.id).map { VocabItem(word: $0.word, translation: $0.meaning, example: $0.word) }
            : week.vocabulary
        for (idx, item) in words.prefix(3).enumerated() {
            items.append(speakDrill(id: "\(node.id)-speak-\(idx)", text: item.word, hint: item.translation))
            items.append(DrillItem(
                id: "\(node.id)-listen-\(idx)",
                kind: .listenSelect,
                prompt: item.word,
                hint: "Listen, then choose the meaning",
                speakText: item.word,
                options: distractors(correct: item.translation, pool: words.map(\.translation), count: 3),
                answer: item.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(item.word) means \(item.translation)."
            ))
            items.append(writeDrill(id: "\(node.id)-write-\(idx)", prompt: "Write the word you hear", answer: item.word))
        }
        return Array(items.prefix(8))
    }

    private static func stageReviewDrills(week: CourseWeek, course: LanguageCourse, node: LessonNode, recentPercent: Int) -> [DrillItem] {
        let band = CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: UserProfileStore.shared.ageBand)
        var items: [DrillItem] = []
        switch band {
        case .alphabet:
            items.append(contentsOf: alphabetDrills(course: course, node: node).prefix(2))
            items.append(contentsOf: alphabetPhraseDrills(course: course, node: node).prefix(2))
            items.append(contentsOf: alphabetListenSpeakDrills(course: course, node: node).prefix(3))
        case .words:
            items.append(contentsOf: firstWordDrills(course: course, week: week, node: node).prefix(2))
            items.append(contentsOf: firstPhraseDrills(course: course, week: week, node: node).prefix(2))
            items.append(contentsOf: firstWordListenSpeakDrills(course: course, week: week, node: node).prefix(3))
        case .shortPhrase, .sentence, .paragraph:
            let lang = GrammarCoach.languageCode(forCourseId: course.id)
            let pack = LevelExerciseBank.pack(for: course, week: week)
            return reviewDrills(week: week, lang: lang, pack: pack, course: course, hard: false, unitIndex: node.unitIndex, recentPercent: recentPercent)
        }
        return Array(items.prefix(8))
    }

    private static func shortPhraseDrills(week: CourseWeek, course: LanguageCourse, node: LessonNode, recentPercent: Int) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let lines = cityLines(week: week, lang: lang).filter {
            let count = tokens(for: $0.line, languageCode: lang).count
            return (2...4).contains(count)
        }
        let phrases = lines.isEmpty ? cityLines(week: week, lang: lang) : lines
        var items: [DrillItem] = []
        for (idx, line) in phrases.prefix(4).enumerated() {
            let tiles = tokens(for: line.line, languageCode: lang)
            let answer = tiles.joined(separator: lang == "ja" ? "" : " ")
            items.append(DrillItem(
                id: "\(node.id)-short-listen-\(idx)",
                kind: .listenSelect,
                prompt: line.line,
                hint: "Listen, then choose the meaning",
                speakText: line.line,
                options: distractors(correct: line.translation, pool: phrases.map(\.translation) + week.vocabulary.map(\.translation), count: 3),
                answer: line.translation,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: "\(line.line) = \(line.translation)"
            ))
            if tiles.count >= 2 {
                items.append(DrillItem(
                    id: "\(node.id)-short-bank-\(idx)",
                    kind: .wordBank,
                    prompt: line.translation,
                    hint: "Build the phrase",
                    speakText: answer,
                    options: [],
                    answer: answer,
                    tiles: bankTiles(answer: tiles, pool: week.vocabulary.flatMap { tokens(for: $0.word, languageCode: lang) } + phrases.flatMap { tokens(for: $0.line, languageCode: lang) }, lang: lang),
                    pairs: [],
                    compareLeft: "",
                    compareRight: "",
                    explanation: answer
                ))
            }
        }
        let matchPairs = phrases.prefix(4).map { MatchPair(left: $0.line, right: $0.translation) }
        if matchPairs.count >= 2 {
            items.append(matchDrill(id: "\(node.id)-short-match", pairs: Array(matchPairs)))
        }
        return balancedStageSession(items, week: week, course: course, node: node, limit: 8)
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

    private static func wordDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, course: LanguageCourse, unitIndex: Int, recentPercent: Int) -> [DrillItem] {
        let beginner = isBeginnerLevel(week: week, unitIndex: unitIndex)
        let vocab = (week.vocabulary.isEmpty ? pack.words : week.vocabulary).shuffled()
        var pieces = vocab.map { piece(from: $0, lang: lang, beginner: beginner, boxLimit: stageBoxLimit(week: week, unitIndex: unitIndex)) }
        if unitIndex <= 1 {
            pieces = pieces.filter { $0.tokens.count <= 1 }
        } else if beginner {
            pieces.append(contentsOf: shortSentencePieces(week: week, pack: pack, lang: lang))
        }
        pieces = balancedPieces(pieces, recentPercent: recentPercent, beginner: beginner || unitIndex <= 1)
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
        return balancedStageSession(
            session,
            week: week,
            course: course,
            node: LessonNode(id: "w\(week.week)-words", unitIndex: unitIndex, weekNumber: week.week, kind: .words, title: "Words", subtitle: ""),
            limit: 10
        )
    }

    private static func phraseDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, course: LanguageCourse, unitIndex: Int, recentPercent: Int) -> [DrillItem] {
        let beginner = isBeginnerLevel(week: week, unitIndex: unitIndex)
        let boxLimit = stageBoxLimit(week: week, unitIndex: unitIndex)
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
            if tiles.count > boxLimit {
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
            if unitIndex > 1 {
                items.append(speakDrill(id: "w\(week.week)-speak-line-\(idx)", text: line.line, hint: line.translation))
            }
        }
        let matchSource = week.vocabulary.count >= 2 ? week.vocabulary : pack.words
        if matchSource.count >= 2 {
            items.insert(matchDrill(id: "w\(week.week)-phrase-match", pairs: Array(matchSource.shuffled().prefix(4)).map { MatchPair(left: $0.word, right: $0.translation) }), at: 0)
        }
        return balancedStageSession(
            items,
            week: week,
            course: course,
            node: LessonNode(id: "w\(week.week)-phrases", unitIndex: unitIndex, weekNumber: week.week, kind: .phrases, title: "Phrases", subtitle: ""),
            limit: 10
        )
    }

    private static func grammarDrills(week: CourseWeek, lang: String, course: LanguageCourse) -> [DrillItem] {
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
            if week.week > 1 {
                items.append(speakDrill(id: "w\(week.week)-g-speak-\(idx)", text: sentence, hint: week.grammar.title))
            }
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
        return balancedStageSession(
            items,
            week: week,
            course: course,
            node: LessonNode(id: "w\(week.week)-grammar", unitIndex: week.week, weekNumber: week.week, kind: .grammar, title: "Grammar", subtitle: ""),
            limit: 10
        )
    }

    private static func listenSpeakDrills(week: CourseWeek, lang: String, course: LanguageCourse) -> [DrillItem] {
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
            let earlyWord = week.vocabulary.indices.contains(idx) ? week.vocabulary[idx] : week.vocabulary.first
            let speakText = week.week <= 1 ? (earlyWord?.word ?? line.line) : line.line
            let speakHint = week.week <= 1 ? (earlyWord?.translation ?? line.translation) : "Say this sentence"
            items.append(speakDrill(id: "w\(week.week)-ls-speak-\(idx)", text: speakText, hint: speakHint))
            let typeAnswer = week.week <= 1 ? speakText : line.line
            items.append(DrillItem(
                id: "w\(week.week)-ls-type-\(idx)",
                kind: .typeListen,
                prompt: week.week <= 1 ? "Type the word you hear" : "Type the sentence you hear",
                hint: week.week <= 1 ? speakHint : line.translation,
                speakText: typeAnswer,
                options: [],
                answer: typeAnswer,
                tiles: [],
                pairs: [],
                compareLeft: "",
                compareRight: "",
                explanation: typeAnswer
            ))
        }
        return balancedStageSession(
            items,
            week: week,
            course: course,
            node: LessonNode(id: "w\(week.week)-listenSpeak", unitIndex: week.week, weekNumber: week.week, kind: .listenSpeak, title: "Listen & speak", subtitle: ""),
            limit: 10
        )
    }

    private static func reviewDrills(week: CourseWeek, lang: String, pack: LevelExercisePack, course: LanguageCourse, hard: Bool, unitIndex: Int, recentPercent: Int) -> [DrillItem] {
        var items = wordDrills(week: week, lang: lang, pack: pack, course: course, unitIndex: unitIndex, recentPercent: recentPercent)
        items.append(contentsOf: phraseDrills(week: week, lang: lang, pack: pack, course: course, unitIndex: unitIndex, recentPercent: recentPercent))
        items.append(contentsOf: grammarDrills(week: week, lang: lang, course: course))
        return balancedStageSession(
            items,
            week: week,
            course: course,
            node: LessonNode(id: "w\(week.week)-\(hard ? "checkpoint" : "review")", unitIndex: unitIndex, weekNumber: week.week, kind: hard ? .checkpoint : .review, title: hard ? "Checkpoint" : "Unit review", subtitle: ""),
            limit: hard ? 12 : 10
        )
    }

    private static func matchDrill(id: String, pairs: [MatchPair]) -> DrillItem {
        DrillItem(
            id: id,
            kind: .matchPairs,
            prompt: "Match the words",
            hint: "Move each English word beside its match",
            speakText: "",
            options: [],
            answer: "",
            tiles: [],
            pairs: pairs,
            compareLeft: "",
            compareRight: "",
            explanation: "Each word on the left matches the English word beside it."
        )
    }

    private static func piece(from item: VocabItem, lang: String, beginner: Bool, boxLimit: Int) -> LessonPiece {
        var tokens = tokens(for: item.word, languageCode: lang)
        if tokens.isEmpty { tokens = [item.word] }
        tokens = Array(tokens.prefix(beginner ? min(2, boxLimit) : boxLimit))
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

    private static func balancedStageSession(
        _ items: [DrillItem],
        week: CourseWeek,
        course: LanguageCourse,
        node: LessonNode,
        limit: Int
    ) -> [DrillItem] {
        let lang = GrammarCoach.languageCode(forCourseId: course.id)
        let pace = practicePace(unitIndex: node.unitIndex, kind: node.kind)
        var pool = items.filter { allows($0, pace: pace, lang: lang) }
        let vocab = week.vocabulary
        if !pool.contains(where: { $0.kind == .wordBank }) {
            let limit = pace == .easy ? 1 : stageBoxLimit(week: week, unitIndex: node.unitIndex)
            let beginner = isBeginnerLevel(week: week, unitIndex: node.unitIndex)
            var fallback: LessonPiece?
            if pace != .easy, let line = week.dialogue.first(where: { tokens(for: $0.line, languageCode: lang).count <= limit && tokens(for: $0.line, languageCode: lang).count >= 1 }) {
                let lineTokens = tokens(for: line.line, languageCode: lang)
                fallback = LessonPiece(target: lineTokens.joined(separator: lang == "ja" ? "" : " "), english: line.translation, tokens: lineTokens)
            } else if let word = vocab.first(where: { tokens(for: $0.word, languageCode: lang).count <= limit }) ?? vocab.first {
                fallback = piece(from: word, lang: lang, beginner: beginner, boxLimit: limit)
            }
            if let fallback {
                pool.append(puzzleDrill(id: "\(node.id)-box", piece: fallback, week: week, lang: lang, beginner: beginner, preferMeaning: false))
            }
        }
        if pace != .easy, !pool.contains(where: { $0.kind == .speak }) {
            let spoken = speakTarget(week: week, lang: lang, pace: pace)
            pool.append(speakDrill(id: "\(node.id)-speak", text: spoken.text, hint: spoken.hint))
        }
        if !pool.contains(where: { $0.kind == .matchPairs }) {
            let source = vocab.count >= 2 ? vocab : week.vocabulary
            if source.count >= 2 {
                pool.append(matchDrill(id: "\(node.id)-match", pairs: Array(source.prefix(4)).map { MatchPair(left: $0.word, right: $0.translation) }))
            }
        }
        if pace == .challenge, !pool.contains(where: { $0.kind == .typeListen }) {
            let answer = week.dialogue.first?.line ?? vocab.first?.word ?? week.grammar.example
            let prompt = week.dialogue.first?.translation ?? vocab.first?.translation ?? "Write this in \(course.name)"
            pool.append(writeDrill(id: "\(node.id)-write", prompt: prompt, answer: answer))
        } else if pace == .steady, !pool.contains(where: { $0.kind == .typeListen }), let word = vocab.first {
            pool.append(writeDrill(id: "\(node.id)-write", prompt: word.translation, answer: word.word))
        }

        var chosen: [DrillItem] = []
        func take(_ predicate: (DrillItem) -> Bool, count: Int) {
            for item in pool where predicate(item) && !chosen.contains(where: { $0.id == item.id }) && chosen.filter(predicate).count < count {
                chosen.append(item)
            }
        }
        take({ $0.kind == .selectMeaning || $0.kind == .listenSelect }, count: pace == .easy ? 3 : 2)
        take({ $0.kind == .matchPairs }, count: 1)
        take({ $0.kind == .wordBank || $0.kind == .fillBlank || $0.kind == .selectWord }, count: pace == .easy ? 3 : 2)
        take({ isBoxKind($0.kind) }, count: 4)
        take({ $0.kind == .compare }, count: 1)
        if pace != .easy {
            take({ $0.kind == .speak }, count: pace == .steady ? 1 : 2)
        }
        if pace != .easy {
            take({ $0.kind == .typeListen }, count: 1)
        }
        for item in pool where chosen.count < limit && !chosen.contains(where: { $0.id == item.id }) {
            chosen.append(item)
        }
        return Array(chosen.prefix(limit)).sorted { sessionRank($0) < sessionRank($1) }
    }

    private enum PracticePace {
        case easy
        case steady
        case challenge
    }

    private static func practicePace(unitIndex: Int, kind: LessonNodeKind) -> PracticePace {
        if unitIndex <= 1 {
            switch kind {
            case .words, .phrases:
                return .easy
            case .grammar, .listenSpeak, .review, .checkpoint:
                return .steady
            }
        }
        if unitIndex <= 3 {
            return kind == .words ? .easy : .steady
        }
        if unitIndex <= 6 {
            switch kind {
            case .words, .phrases, .grammar:
                return .steady
            case .listenSpeak, .review, .checkpoint:
                return .challenge
            }
        }
        return .challenge
    }

    private static func allows(_ item: DrillItem, pace: PracticePace, lang: String) -> Bool {
        let length = tokens(for: item.answer, languageCode: lang).count
        switch pace {
        case .easy:
            if item.kind == .speak || item.kind == .typeListen { return false }
            if item.kind == .wordBank { return length <= 2 }
            if item.kind == .selectMeaning || item.kind == .listenSelect || item.kind == .selectWord {
                return promptLength(item, lang: lang) <= 2
            }
            return true
        case .steady:
            if item.kind == .speak || item.kind == .typeListen { return length <= 2 }
            if item.kind == .selectMeaning || item.kind == .listenSelect {
                return promptLength(item, lang: lang) <= 4
            }
            return true
        case .challenge:
            return true
        }
    }

    private static func promptLength(_ item: DrillItem, lang: String) -> Int {
        let text = item.speakText.isEmpty ? item.prompt : item.speakText
        return tokens(for: text, languageCode: lang).count
    }

    private static func speakTarget(week: CourseWeek, lang: String, pace: PracticePace) -> (text: String, hint: String) {
        let maxTokens = pace == .challenge ? 8 : 2
        if let word = week.vocabulary.first(where: {
            let count = tokens(for: $0.word, languageCode: lang).count
            return count >= 1 && count <= maxTokens
        }) {
            return (word.word, word.translation)
        }
        if pace == .challenge, let line = week.dialogue.first {
            return (line.line, line.translation)
        }
        let fallback = week.vocabulary.first
        return (fallback?.word ?? week.grammar.example, fallback?.translation ?? week.grammar.title)
    }

    private static func sessionRank(_ item: DrillItem) -> Int {
        switch item.kind {
        case .selectMeaning, .listenSelect: return 0
        case .matchPairs: return 1
        case .selectWord, .fillBlank: return 2
        case .wordBank: return 3
        case .compare: return 4
        case .speak: return 5
        case .typeListen: return 6
        }
    }

    private static func isBoxKind(_ kind: DrillKind) -> Bool {
        switch kind {
        case .selectMeaning, .selectWord, .listenSelect, .fillBlank, .wordBank:
            return true
        default:
            return false
        }
    }

    private static func writeDrill(id: String, prompt: String, answer: String) -> DrillItem {
        DrillItem(
            id: id,
            kind: .typeListen,
            prompt: prompt,
            hint: "Write the answer",
            speakText: answer,
            options: [],
            answer: answer,
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: answer
        )
    }

    private static func speakDrill(id: String, text: String, hint: String, prompt: String? = nil) -> DrillItem {
        let letterPrompt = hint == "Say the letter name"
        return DrillItem(
            id: id,
            kind: .speak,
            prompt: prompt ?? text,
            hint: hint,
            speakText: text,
            options: [],
            answer: text,
            tiles: [],
            pairs: [],
            compareLeft: "",
            compareRight: "",
            explanation: letterPrompt ? "Say the letter name." : "Listen, then say the sentence."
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
