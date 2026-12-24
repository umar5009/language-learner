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
    let lower: String

    var form: String {
        lower == glyph ? glyph : "\(glyph) \(lower)"
    }
}

struct LetterPair: Hashable {
    let nativeUpper: String
    let nativeLower: String
    let learnUpper: String
    let learnLower: String
    let hasNative: Bool

    var nativeForm: String {
        nativeLower == nativeUpper ? nativeUpper : "\(nativeUpper) \(nativeLower)"
    }

    var learnForm: String {
        learnLower == learnUpper ? learnUpper : "\(learnUpper) \(learnLower)"
    }
}

enum CourseStartCatalog {
    static func startUnit(for startLevel: String) -> Int {
        switch startLevel {
        case "a2": return 6
        case "b1": return 8
        case "b2": return 9
        default: return 1
        }
    }

    static func band(unitIndex: Int, ageBand: String) -> CourseBand {
        let young = ageBand == "child" || ageBand == "teen"
        if unitIndex <= 1 { return .alphabet }
        if unitIndex == 2 { return .words }
        if young && unitIndex <= 3 { return .words }
        if unitIndex <= 5 { return .shortPhrase }
        if unitIndex <= 8 { return .sentence }
        return .paragraph
    }

    static func glyphs(for courseId: String) -> [ScriptGlyph] {
        glyphs(forLanguage: languageCode(forCourseId: courseId))
    }

    static func glyphs(forLanguage code: String) -> [ScriptGlyph] {
        switch String(code.prefix(2)).lowercased() {
        case "de":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z Ä Ö Ü ß")
        case "es":
            return letters("A B C D E F G H I J K L M N Ñ O P Q R S T U V W X Y Z")
        case "fr":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z É È Ç")
        case "sv":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z Å Ä Ö")
        case "cs":
            return letters("A Á B C Č D Ď E É Ě F G H I Í J K L M N Ň O Ó P R Ř S Š T Ť U Ú Ů V Y Ý Z Ž")
        case "fi":
            return letters("A B C D E F G H I J K L M N O P R S T U V Y Ä Ö")
        case "pt":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z Ã Õ Ç")
        case "it":
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z")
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
            return letters("A B C D E F G H I J K L M N O P Q R S T U V W X Y Z")
        }
    }

    static func letterPairs(learningCourseId: String, nativeLanguage: String) -> [LetterPair] {
        let learning = glyphs(for: learningCourseId)
        let native = glyphs(forLanguage: nativeLanguage)
        return learning.map { learn in
            let match = native.first { $0.name.localizedCaseInsensitiveCompare(learn.name) == .orderedSame }
            return LetterPair(
                nativeUpper: match?.glyph ?? "",
                nativeLower: match?.lower ?? "",
                learnUpper: learn.glyph,
                learnLower: learn.lower,
                hasNative: match != nil
            )
        }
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

    private static func letters(_ raw: String) -> [ScriptGlyph] {
        raw.split(separator: " ").map { part in
            let glyph = String(part)
            return ScriptGlyph(glyph: glyph, name: glyph.lowercased(), lower: lowered(glyph))
        }
    }

    private static func kana(_ rows: [(String, String)]) -> [ScriptGlyph] {
        rows.map { ScriptGlyph(glyph: $0.0, name: $0.1, lower: $0.0) }
    }

    private static func lowered(_ glyph: String) -> String {
        glyph == "ß" ? "ß" : glyph.lowercased()
    }
}
