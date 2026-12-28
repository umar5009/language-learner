import Foundation

struct LevelSentence: Hashable, Identifiable {
    var id: String { target + "|" + english }
    let target: String
    let english: String
}

struct LevelExercisePack: Hashable {
    let courseId: String
    let level: String
    let words: [VocabItem]
    let sentences: [LevelSentence]
}

/// Static, level-wise bilingual exercises built from the bundled course words and sentences.
enum LevelExerciseBank {
    static func pack(for course: LanguageCourse, level: String) -> LevelExercisePack {
        let weeks = course.weeks(forLevel: level)
        let source = weeks.isEmpty ? course.weeks : weeks
        var words: [VocabItem] = []
        var seenWords = Set<String>()
        var sentences: [LevelSentence] = []
        var seenSentences = Set<String>()

        for week in source {
            for item in week.vocabulary {
                let key = item.word.lowercased()
                if seenWords.insert(key).inserted {
                    words.append(item)
                }
            }
            for line in week.dialogue {
                let sentence = LevelSentence(target: line.line, english: line.translation)
                if seenSentences.insert(sentence.id).inserted {
                    sentences.append(sentence)
                }
            }
            if !week.grammar.example.isEmpty {
                let sentence = LevelSentence(target: week.grammar.example, english: week.grammar.title)
                if seenSentences.insert(sentence.id).inserted {
                    sentences.append(sentence)
                }
            }
        }

        return LevelExercisePack(courseId: course.id, level: level, words: words, sentences: sentences)
    }

    static func pack(for course: LanguageCourse, week: CourseWeek) -> LevelExercisePack {
        var words: [VocabItem] = []
        var seenWords = Set<String>()
        var sentences: [LevelSentence] = []
        var seenSentences = Set<String>()
        for item in week.vocabulary {
            let key = item.word.lowercased()
            if seenWords.insert(key).inserted {
                words.append(item)
            }
        }
        for line in week.dialogue {
            let sentence = LevelSentence(target: line.line, english: line.translation)
            if seenSentences.insert(sentence.id).inserted {
                sentences.append(sentence)
            }
        }
        if !week.grammar.example.isEmpty {
            let sentence = LevelSentence(target: week.grammar.example, english: week.grammar.title)
            if seenSentences.insert(sentence.id).inserted {
                sentences.append(sentence)
            }
        }
        return LevelExercisePack(courseId: course.id, level: week.level, words: words, sentences: sentences)
    }

    static func matchPairs(from pack: LevelExercisePack, limit: Int = 4) -> [MatchPair] {
        Array(pack.words.prefix(max(limit, 2))).map {
            MatchPair(left: $0.word, right: $0.translation)
        }
    }
}
