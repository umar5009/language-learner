import Foundation

enum CourseBand: String {
    case alphabet
    case words
    case shortPhrase
    case sentence
    case paragraph
}

struct ScriptGlyph: Hashable {
    let glyph: String
    let name: String
    let spokenName: String
    let lower: String

    var form: String {
        let base = lower == glyph ? glyph : "\(glyph) \(lower)"
        return spokenName.isEmpty ? base : "\(base) (\(spokenName))"
    }
}

struct LetterPair: Hashable {
    let nativeUpper: String
    let nativeLower: String
    let nativeSpoken: String
    let learnUpper: String
    let learnLower: String
    let learnSpoken: String
    let pairKey: String
    let hasNative: Bool

    var nativeForm: String {
        Self.form(upper: nativeUpper, lower: nativeLower, spoken: nativeSpoken)
    }

    var learnForm: String {
        Self.form(upper: learnUpper, lower: learnLower, spoken: learnSpoken)
    }

    private static func form(upper: String, lower: String, spoken: String) -> String {
        let base = lower == upper ? upper : "\(upper) \(lower)"
        return spoken.isEmpty ? base : "\(base) (\(spoken))"
    }
}

enum CourseStartCatalog {
    static func startUnit(for startLevel: String, courseId: String? = nil) -> Int {
        PracticePathCatalog.startIndex(for: startLevel, courseId: courseId ?? UserProfileStore.shared.selectedCourseId)
    }

    static func cefrLabel(for unitIndex: Int, courseId: String? = nil) -> String {
        PracticePathCatalog.cefrLabel(forPracticeIndex: unitIndex, courseId: courseId ?? UserProfileStore.shared.selectedCourseId)
    }

    static func level(forPlacementPercent percent: Int, courseId: String? = nil) -> String {
        switch percent {
        case ..<25: return (courseId ?? UserProfileStore.shared.selectedCourseId) == "swedish" ? "a0" : "a1"
        case 25..<40: return "a2"
        case 40..<55: return "b1"
        case 55..<70: return "b2"
        case 70..<85: return "c1"
        default: return "c2"
        }
    }

    static func displayName(for startLevel: String) -> String {
        switch startLevel {
        case "a2": return "A2"
        case "b1": return "B1"
        case "b2": return "B2"
        case "c1": return "C1"
        case "c2": return "C2"
        case "a0": return "A0"
        default: return "A1"
        }
    }

    static func band(unitIndex: Int, ageBand: String, courseId: String? = nil) -> CourseBand {
        let young = ageBand == "child" || ageBand == "teen"
        switch PracticePathCatalog.band(forPracticeIndex: unitIndex, courseId: courseId ?? UserProfileStore.shared.selectedCourseId) {
        case .alphabet: return .alphabet
        case .words: return .words
        case .shortPhrase: return (young && unitIndex <= 3) ? .words : .shortPhrase
        case .sentence: return .sentence
        case .paragraph: return .paragraph
        }
    }

    static func glyphs(for courseId: String) -> [ScriptGlyph] {
        glyphs(forLanguage: languageCode(forCourseId: courseId))
    }

    static func glyphs(forLanguage code: String) -> [ScriptGlyph] {
        switch String(code.prefix(2)).lowercased() {
        case "de":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z Ä Ö Ü ß", language: "de")
        case "es":
            return letters("A B C D E F G H I J K L M N Ñ O P Q R S T U V W X Y Z", language: "es")
        case "fr":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z É È Ç", language: "fr")
        case "sv":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z Å Ä Ö", language: "sv")
        case "cs":
            return letters("A Á B C Č D Ď E É Ě F G H I Í J K L M N Ň O Ó P R Ř S Š T Ť U Ú Ů V Y Ý Z Ž", language: "cs")
        case "fi":
            return letters("A B C D E F G H I J K L M N O P R S T U V Y Ä Ö", language: "fi")
        case "pt":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z Ã Õ Ç", language: "pt")
        case "it":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z", language: "it")
        case "ja":
            return kana([
                ("あ", "a"), ("い", "i"), ("う", "u"), ("え", "e"), ("お", "o"),
                ("か", "ka"), ("き", "ki"), ("く", "ku"), ("け", "ke"), ("こ", "ko"),
                ("さ", "sa"), ("し", "shi"), ("す", "su"), ("せ", "se"), ("そ", "so")
            ])
        case "ko":
            return kana([
                ("ㄱ", "g"), ("ㄴ", "n"), ("ㄷ", "d"), ("ㄹ", "r"), ("ㅁ", "m"),
                ("ㅂ", "b"), ("ㅅ", "s"), ("ㅇ", "ng"), ("ㅈ", "j"), ("ㅎ", "h"),
                ("ㅏ", "a"), ("ㅓ", "eo"), ("ㅗ", "o"), ("ㅜ", "u"), ("ㅡ", "eu"), ("ㅣ", "i")
            ])
        case "ar":
            return kana([
                ("ا", "a"), ("ب", "b"), ("ت", "t"), ("ث", "th"), ("ج", "j"),
                ("ح", "h"), ("د", "d"), ("ر", "r"), ("س", "s"), ("م", "m"), ("ن", "n"), ("ي", "y")
            ])
        case "ur":
            return kana([
                ("ا", "a"), ("ب", "b"), ("پ", "p"), ("ت", "t"), ("ج", "j"),
                ("د", "d"), ("ر", "r"), ("س", "s"), ("ک", "k"), ("م", "m"), ("ن", "n"), ("ے", "e")
            ])
        case "zh":
            return kana([
                ("一", "yi"), ("人", "ren"), ("大", "da"), ("小", "xiao"), ("口", "kou"),
                ("日", "ri"), ("月", "yue"), ("山", "shan"), ("水", "shui"), ("火", "huo")
            ])
        case "hi":
            return kana([
                ("अ", "a"), ("आ", "aa"), ("इ", "i"), ("ई", "ee"), ("उ", "u"),
                ("क", "ka"), ("ख", "kha"), ("ग", "ga"), ("च", "cha"), ("म", "ma"), ("न", "na")
            ])
        default:
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z", language: "en")
        }
    }

    static func letterPairs(learningCourseId: String, nativeLanguage: String) -> [LetterPair] {
        let learning = glyphs(for: learningCourseId)
        let native = glyphs(forLanguage: nativeLanguage)
        let nativeCode = String(nativeLanguage.prefix(2)).lowercased()
        return learning.map { learn in
            let exact = native.first { $0.name.localizedCaseInsensitiveCompare(learn.name) == .orderedSame }
            let base = baseLetter(learn.glyph)
            let fallback = native.first { $0.name.localizedCaseInsensitiveCompare(base) == .orderedSame }
            let match = exact ?? fallback
            return LetterPair(
                nativeUpper: match?.glyph ?? "",
                nativeLower: match?.lower ?? "",
                nativeSpoken: match?.spokenName ?? "",
                learnUpper: learn.glyph,
                learnLower: learn.lower,
                learnSpoken: learn.spokenName,
                pairKey: learn.name,
                hasNative: match != nil
            )
        }
    }

    static func baseLetter(_ glyph: String) -> String {
        if glyph == "ß" || glyph == "ẞ" { return "s" }
        let folded = glyph.folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US_POSIX"))
        let letter = folded.lowercased().filter(\.isLetter)
        return letter.isEmpty ? glyph.lowercased() : letter
    }

    static func letterName(_ glyph: String, language: String) -> String {
        let key = glyph.uppercased()
        let code = String(language.prefix(2)).lowercased()
        if let named = letterNames[code]?[key] ?? letterNames[code]?[glyph] {
            return named
        }
        return glyph == "ß" ? "ß" : glyph.lowercased()
    }

    static func languageCode(forCourseId id: String) -> String {
        switch id {
        case "german": return "de"
        case "spanish": return "es"
        case "french": return "fr"
        case "swedish": return "sv"
        case "japanese": return "ja"
        case "korean": return "ko"
        case "czech": return "cs"
        case "finnish": return "fi"
        default: return "en"
        }
    }

    static func firstWords(for courseId: String) -> [(word: String, meaning: String)] {
        switch courseId {
        case "german":
            return [("Hallo", "hello"), ("Ja", "yes"), ("Nein", "no"), ("Danke", "thank you"), ("Bitte", "please"), ("ich", "I"), ("du", "you"), ("Wasser", "water"), ("eins", "one"), ("zwei", "two")]
        case "spanish":
            return [("Hola", "hello"), ("Sí", "yes"), ("No", "no"), ("Gracias", "thank you"), ("Por favor", "please"), ("yo", "I"), ("tú", "you"), ("agua", "water"), ("uno", "one"), ("dos", "two")]
        case "french":
            return [("Bonjour", "hello"), ("Oui", "yes"), ("Non", "no"), ("Merci", "thank you"), ("S'il vous plaît", "please"), ("je", "I"), ("tu", "you"), ("eau", "water"), ("un", "one"), ("deux", "two")]
        case "swedish":
            return [("Hej", "hello"), ("Ja", "yes"), ("Nej", "no"), ("Tack", "thank you"), ("Snälla", "please"), ("jag", "I"), ("du", "you"), ("vatten", "water"), ("ett", "one"), ("två", "two")]
        case "czech":
            return [("Ahoj", "hello"), ("Ano", "yes"), ("Ne", "no"), ("Děkuji", "thank you"), ("Prosím", "please"), ("já", "I"), ("ty", "you"), ("voda", "water"), ("jedna", "one"), ("dva", "two")]
        case "finnish":
            return [("Hei", "hello"), ("Kyllä", "yes"), ("Ei", "no"), ("Kiitos", "thank you"), ("Ole hyvä", "please"), ("minä", "I"), ("sinä", "you"), ("vesi", "water"), ("yksi", "one"), ("kaksi", "two")]
        case "japanese":
            return [("こんにちは", "hello"), ("はい", "yes"), ("いいえ", "no"), ("ありがとう", "thank you"), ("すみません", "excuse me"), ("わたし", "I"), ("みず", "water"), ("いち", "one"), ("に", "two"), ("さん", "three")]
        case "korean":
            return [("안녕하세요", "hello"), ("네", "yes"), ("아니요", "no"), ("감사합니다", "thank you"), ("주세요", "please"), ("저", "I"), ("물", "water"), ("일", "one"), ("이", "two"), ("삼", "three")]
        default:
            return [("hello", "a greeting"), ("yes", "agreement"), ("no", "refusal"), ("please", "a polite request"), ("thanks", "gratitude"), ("I", "the speaker"), ("you", "the listener"), ("water", "a drink"), ("one", "the number 1"), ("two", "the number 2")]
        }
    }

    private static func letters(_ raw: String, language: String) -> [ScriptGlyph] {
        raw.split(separator: " ").map { part in
            let glyph = String(part)
            return ScriptGlyph(
                glyph: glyph,
                name: glyph.lowercased(),
                spokenName: letterName(glyph, language: language),
                lower: lowered(glyph)
            )
        }
    }

    private static func kana(_ rows: [(String, String)]) -> [ScriptGlyph] {
        rows.map { ScriptGlyph(glyph: $0.0, name: $0.1, spokenName: $0.1, lower: $0.0) }
    }

    private static let letterNames: [String: [String: String]] = [
        "en": [
            "A": "ay", "B": "bee", "C": "see", "D": "dee", "E": "ee", "F": "ef", "G": "jee",
            "H": "aitch", "I": "eye", "J": "jay", "K": "kay", "L": "el", "M": "em", "N": "en",
            "O": "oh", "P": "pee", "Q": "cue", "R": "ar", "S": "ess", "T": "tee", "U": "you",
            "V": "vee", "W": "double-u", "X": "ex", "Y": "why", "Z": "zee",
            "Å": "å", "Ä": "ä", "Ö": "ö", "Ñ": "enye", "ß": "sharp s", "Ü": "u umlaut",
            "É": "e acute", "È": "e grave", "Ç": "c cedilla"
        ],
        "sv": [
            "A": "a", "B": "be", "C": "se", "D": "de", "E": "e", "F": "eff", "G": "ge",
            "H": "hå", "I": "i", "J": "ji", "K": "kå", "L": "ell", "M": "em", "N": "en",
            "O": "o", "P": "pe", "Q": "ku", "R": "ärr", "S": "ess", "T": "te", "U": "u",
            "V": "ve", "W": "dubbel-ve", "X": "eks", "Y": "y", "Z": "säta",
            "Å": "å", "Ä": "ä", "Ö": "ö"
        ],
        "de": [
            "A": "a", "B": "be", "C": "tse", "D": "de", "E": "e", "F": "ef", "G": "ge",
            "H": "ha", "I": "i", "J": "jot", "K": "ka", "L": "el", "M": "em", "N": "en",
            "O": "o", "P": "pe", "Q": "ku", "R": "er", "S": "es", "T": "te", "U": "u",
            "V": "vau", "W": "ve", "X": "iks", "Y": "üpsilon", "Z": "zet",
            "Ä": "ä", "Ö": "ö", "Ü": "ü", "ß": "eszett"
        ],
        "es": [
            "A": "a", "B": "be", "C": "ce", "D": "de", "E": "e", "F": "efe", "G": "ge",
            "H": "hache", "I": "i", "J": "jota", "K": "ka", "L": "ele", "M": "eme", "N": "ene",
            "Ñ": "eñe", "O": "o", "P": "pe", "Q": "cu", "R": "erre", "S": "ese", "T": "te",
            "U": "u", "V": "uve", "W": "uve doble", "X": "equis", "Y": "ye", "Z": "zeta"
        ],
        "fr": [
            "A": "a", "B": "bé", "C": "cé", "D": "dé", "E": "e", "F": "effe", "G": "gé",
            "H": "ache", "I": "i", "J": "ji", "K": "ka", "L": "elle", "M": "emme", "N": "enne",
            "O": "o", "P": "pé", "Q": "ku", "R": "erre", "S": "esse", "T": "té", "U": "u",
            "V": "vé", "W": "double vé", "X": "iks", "Y": "i grec", "Z": "zède",
            "É": "é", "È": "è", "Ç": "cé cédille"
        ]
    ]

    private static func lowered(_ glyph: String) -> String {
        glyph == "ß" ? "ß" : glyph.lowercased()
    }
}
