import Foundation

struct SentenceRule: Equatable {
    let title: String
    let rule: String
    let pattern: [String]
    let example: String
    let english: String
}

enum SentenceRuleCatalog {
    static func rule(
        courseId: String,
        week: CourseWeek,
        sentence: String,
        uiLanguage: String
    ) -> SentenceRule {
        let example = displaySentence(sentence, week: week)
        let english = englishTranslation(of: example, week: week)
        let language = WordHintCatalog.explanationLanguage(
            nativeLanguage: uiLanguage,
            learningCourseId: courseId
        )
        let englishRule = ruleText(courseId: courseId, week: week.week, sentence: example)
        return SentenceRule(
            title: week.grammar.title,
            rule: WordHintCatalog.native(englishRule, language: language),
            pattern: pattern(courseId: courseId, week: week.week, sentence: example),
            example: example,
            english: english
        )
    }

    static func hint(
        courseId: String,
        week: CourseWeek,
        sentence: String,
        uiLanguage: String
    ) -> WordHint {
        let item = rule(courseId: courseId, week: week, sentence: sentence, uiLanguage: uiLanguage)
        let language = WordHintCatalog.explanationLanguage(
            nativeLanguage: uiLanguage,
            learningCourseId: courseId
        )
        return WordHint(
            word: WordHintCatalog.native("Rule", language: language),
            synonym: item.rule,
            sentence: item.english,
            sentenceMeaning: item.english,
            language: language,
            isRule: true
        )
    }

    static func englishTranslation(of sentence: String, week: CourseWeek) -> String {
        let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        for candidate in candidates(for: trimmed) {
            if let hit = WordHintExamples.english(for: candidate) {
                return hit
            }
        }
        let plain = stripped(trimmed)
        if let line = week.dialogue.first(where: { stripped($0.line) == plain }) {
            return line.translation
        }
        if let vocab = week.vocabulary.first(where: { stripped($0.example) == plain }) {
            return WordHintExamples.english(for: vocab.example) ?? vocab.translation
        }
        if stripped(week.grammar.example) == plain {
            let parts = splitSentences(week.grammar.example)
            if parts.count > 1 {
                return parts.map { englishTranslation(of: $0, week: week) }.joined(separator: " ")
            }
        }
        return trimmed
    }

    private static func displaySentence(_ sentence: String, week: CourseWeek) -> String {
        let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasSuffix(".") || trimmed.hasSuffix("?") || trimmed.hasSuffix("!") {
            return trimmed
        }
        let plain = stripped(trimmed)
        if let line = week.dialogue.first(where: { stripped($0.line) == plain }) {
            return line.line
        }
        if let vocab = week.vocabulary.first(where: { stripped($0.example) == plain }) {
            return vocab.example
        }
        if let part = splitSentences(week.grammar.example).first(where: { stripped($0) == plain }) {
            return part.hasSuffix(".") || part.hasSuffix("?") || part.hasSuffix("!") ? part : part + ending(for: week.grammar.example, part: part)
        }
        return trimmed + "."
    }

    private static func ending(for example: String, part: String) -> String {
        if example.contains(part + "?") { return "?" }
        if example.contains(part + "!") { return "!" }
        return "."
    }

    private static func ruleText(courseId: String, week: Int, sentence: String) -> String {
        let code = CourseStartCatalog.languageCode(forCourseId: courseId)
        switch code {
        case "sv":
            return swedishRule(week: week, sentence: sentence)
        case "de":
            return germanRule(week: week, sentence: sentence)
        case "es":
            return spanishRule(week: week, sentence: sentence)
        case "fr":
            return frenchRule(week: week, sentence: sentence)
        default:
            return englishRule(week: week, sentence: sentence)
        }
    }

    private static func swedishRule(week: Int, sentence: String) -> String {
        switch week {
        case 1:
            return "Name the letter, then say what it is. Keep that order."
        case 2:
            return "A first Swedish word can stand alone: hej, ja, nej, tack."
        case 3:
            return "Start with the greeting or Jag heter, then the name."
        case 4:
            return "Ask for the thing, then add tack. Keep the words in that order."
        case 5:
            return "Start with Det här är, then the person."
        case 6:
            if startsWithTime(sentence) {
                return "If a time word comes first, keep the verb second and put the person after it."
            }
            return "Put the person first, then the verb, then the rest. If a time word comes first, the verb stays second."
        case 7:
            return sentence.contains("?")
                ? "Start a place question with Var ligger, then the place."
                : "Name the place, then the verb, then where it is."
        case 8:
            if startsWithTime(sentence) {
                return "Put the time word first, keep the verb second, and put the person after the verb."
            }
            return "For a plan, put ska before the action. For yesterday, use the past verb after the person."
        case 9:
            return "Start with Jag tycker, then the opinion, and use eftersom for the reason."
        case 10:
            return "Use har plus the supine for experience, then add eftersom for the reason."
        default:
            return "Balance both sides: å ena sidan, then å andra sidan, and close with a clear conclusion."
        }
    }

    private static func germanRule(week: Int, sentence: String) -> String {
        switch week {
        case 1:
            return "Name the letter, then say what it is. Keep that order."
        case 2:
            return "A first German word can stand alone: hallo, ja, nein, danke."
        case 3:
            return "Start with the greeting or Ich heiße, then the name."
        case 4:
            return "Ask for the thing, then add bitte. Keep the words in that order."
        case 5:
            return "Start with Das ist, then the person."
        case 6:
            return "Keep the verb in second place. If the verb splits, send the second part to the end."
        case 7:
            return sentence.contains("?")
                ? "Start a place question with Wo ist, then the place."
                : "Name the place, then ist, then where it is."
        case 8:
            if startsWithTime(sentence) {
                return "Put the time word first, keep the verb second, and put the person after the verb."
            }
            return "Use werden or a time word for a plan, and the perfect for yesterday."
        case 9:
            return "Start with Ich denke, then the opinion, and use weil for the reason. After weil, the verb goes last."
        case 10:
            return "Use the perfect for work experience, then add weil and send the verb to the end."
        default:
            return "Balance both sides: einerseits, then andererseits, and close with a clear conclusion."
        }
    }

    private static func spanishRule(week: Int, sentence: String) -> String {
        switch week {
        case 1:
            return "Name the letter, then say what it is. Keep that order."
        case 2:
            return "A first Spanish word can stand alone: hola, sí, no, gracias."
        case 3:
            return "Start with the greeting or Me llamo, then the name."
        case 4:
            return "Ask for the thing, then add por favor. Keep the words in that order."
        case 5:
            return "Start with Este es or Esta es, then the person."
        case 6:
            return "Put the person or the verb first, then the rest. Spanish can leave the person out."
        case 7:
            return sentence.contains("?")
                ? "Start a place question with ¿Dónde está?, then the place."
                : "Name the place, then está, then where it is."
        case 8:
            return "Use voy a or a time word for a plan, and the past verb for yesterday."
        case 9:
            return "Start with Creo que, then the opinion, and use porque for the reason."
        case 10:
            return "Use he plus the participle for experience, then add porque for the reason."
        default:
            return "Balance both sides: por un lado, then por otro lado, and close with a clear conclusion."
        }
    }

    private static func frenchRule(week: Int, sentence: String) -> String {
        switch week {
        case 1:
            return "Name the letter, then say what it is. Keep that order."
        case 2:
            return "A first French word can stand alone: bonjour, oui, non, merci."
        case 3:
            return "Start with the greeting or Je m'appelle, then the name."
        case 4:
            return "Ask for the thing, then add s'il vous plaît. Keep the words in that order."
        case 5:
            return "Start with Voici, then the person."
        case 6:
            return "Put the person first, then the verb, then the rest."
        case 7:
            return sentence.contains("?")
                ? "Start a place question with Où est, then the place."
                : "Name the place, then est, then where it is."
        case 8:
            return "Use je vais for a plan, and the passé composé for yesterday."
        case 9:
            return "Start with Je pense que, then the opinion, and use parce que for the reason."
        case 10:
            return "Use the passé composé for experience, then add parce que for the reason."
        default:
            return "Balance both sides: d'un côté, then de l'autre, and close with a clear conclusion."
        }
    }

    private static func englishRule(week: Int, sentence: String) -> String {
        switch week {
        case 1:
            return "Name the letter, then say what it is. Keep that order."
        case 2:
            return "A first English word can stand alone: hello, yes, no, please."
        case 3:
            return "Start with the greeting or My name is, then the name."
        case 4:
            return "Ask for the thing, then add please. Keep the words in that order."
        case 5:
            return "Start with This is, then the person."
        case 6:
            return "Put the person first, then the verb, then the rest."
        case 7:
            return sentence.contains("?")
                ? "Start a place question with Where is, then the place."
                : "Name the place, then is, then where it is."
        case 8:
            return "Use going to for a plan, and the past verb for yesterday."
        case 9:
            return "Start with I think, then the opinion, and use because for the reason."
        case 10:
            return "Use have plus the past participle for experience, then add because for the reason."
        default:
            return "Balance both sides: on the one hand, then on the other hand, and close with a clear conclusion."
        }
    }

    private static func pattern(courseId: String, week: Int, sentence: String) -> [String] {
        let code = CourseStartCatalog.languageCode(forCourseId: courseId)
        if week <= 2 {
            return ["Word", "Meaning"]
        }
        if sentence.contains("?") {
            return code == "sv" ? ["Question", "Place"] : ["Question", "Place"]
        }
        if startsWithTime(sentence) {
            return ["Time", "Verb", "Person"]
        }
        switch week {
        case 3:
            return ["Greeting", "Name"]
        case 4:
            return ["Thing", "Please"]
        case 5:
            return ["This is", "Person"]
        case 8:
            return ["Person", "Verb", "Rest"]
        case 9:
            return ["Opinion", "Reason"]
        default:
            return ["Person", "Verb", "Rest"]
        }
    }

    private static func startsWithTime(_ sentence: String) -> Bool {
        let first = sentence
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ")
            .first
            .map(String.init)?
            .lowercased()
            .trimmingCharacters(in: CharacterSet(charactersIn: "¿¡")) ?? ""
        let times: Set<String> = [
            "på", "idag", "igår", "imorgon", "am", "heute", "gestern", "morgen",
            "ayer", "hoy", "mañana", "hier", "aujourd'hui", "demain", "yesterday",
            "today", "tomorrow", "in", "at", "on"
        ]
        return times.contains(first)
    }

    private static func candidates(for sentence: String) -> [String] {
        let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        var values = [trimmed]
        for mark in [".", "?", "!"] where !trimmed.hasSuffix(mark) {
            values.append(trimmed + mark)
        }
        return values
    }

    private static func stripped(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: ".!?¿¡"))
            .lowercased()
    }

    private static func splitSentences(_ text: String) -> [String] {
        text.components(separatedBy: CharacterSet(charactersIn: ".!?"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count >= 2 }
    }
}
