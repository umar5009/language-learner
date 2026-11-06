import Foundation

/// Sound, stress, and accent scores from recognizer confidence, timing, and phone contrasts.
struct PronunciationFeedback: Equatable {
    let sounds: Int
    let stress: Int
    let accent: Int
    let overall: Int
    let notes: [String]

    var weakestLabel: String {
        let ranked = [("sounds", sounds), ("stress", stress), ("accent", accent)]
        return ranked.min(by: { $0.1 < $1.1 })?.0 ?? "sounds"
    }
}

enum PronunciationScorer {
    /// Scores the recording itself. Text similarity to a model sentence is not used.
    static func score(sample: SpeechSample, languageCode: String) -> PronunciationFeedback? {
        let transcript = sample.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        let segments = sample.segments.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !transcript.isEmpty || !segments.isEmpty else { return nil }

        if segments.isEmpty {
            return PronunciationFeedback(
                sounds: 60,
                stress: 60,
                accent: 70,
                overall: 63,
                notes: ["Word timing was missing, so sound and stress scores are limited."]
            )
        }

        let hasConfidence = segments.contains { $0.confidence > 0.01 }
        let acoustic = acousticPercent(segments, hasConfidence: hasConfidence)
        let mismatches = phoneMismatches(in: segments, languageCode: languageCode)
        let unclear = segments.filter { hasConfidence && $0.confidence < 0.42 && $0.text.count > 1 }

        var sounds = Double(acoustic)
        sounds -= Double(min(3, mismatches.filter { $0.kind == .unstable }.count)) * 8
        sounds -= Double(min(3, unclear.count)) * 6
        var soundNotes: [String] = []
        if !hasConfidence {
            soundNotes.append("Sound confidence was not returned; competing pronunciations were used instead.")
        }
        for segment in unclear.prefix(2) {
            soundNotes.append("Unclear sound: \(segment.text).")
        }
        for mismatch in mismatches.filter({ $0.kind == .unstable }).prefix(2) {
            soundNotes.append("Unstable sound in \"\(mismatch.word)\": heard near \"\(mismatch.alternative)\".")
        }

        let stressResult = stressScore(segments, languageCode: languageCode)
        let accentHits = mismatches.filter { $0.kind == .accent }
        var accent = 90.0
        accent -= Double(min(4, accentHits.count)) * 10
        if hasConfidence, acoustic < 50 { accent -= 6 }
        if accentHits.isEmpty, acoustic >= 82 { accent = max(accent, 92) }
        var accentNotes: [String] = []
        for hit in accentHits.prefix(2) {
            accentNotes.append("Accent in \"\(hit.word)\": \(hit.detail).")
        }
        for hit in mismatches.filter({ $0.kind == .finalConsonant }).prefix(1) {
            accent -= 8
            accentNotes.append("Accent in \"\(hit.word)\": \(hit.detail).")
        }

        let soundsInt = clamp(sounds)
        let stressInt = stressResult.score
        let accentInt = clamp(accent)
        let overall = clamp(Double(soundsInt) * 0.45 + Double(stressInt) * 0.30 + Double(accentInt) * 0.25)
        let notes = Array((soundNotes + stressResult.notes + accentNotes).prefix(6))
        return PronunciationFeedback(
            sounds: soundsInt,
            stress: stressInt,
            accent: accentInt,
            overall: overall,
            notes: notes
        )
    }

    private static func acousticPercent(_ segments: [RecognizedSegment], hasConfidence: Bool) -> Int {
        guard hasConfidence else { return 74 }
        let weights = segments.map { max(Double($0.duration), 0.05) }
        let total = weights.reduce(0, +)
        guard total > 0 else { return 74 }
        let weighted = zip(segments, weights).reduce(0.0) { $0 + Double($1.0.confidence) * $1.1 }
        return clamp(weighted / total * 100)
    }

    private static func stressScore(
        _ segments: [RecognizedSegment],
        languageCode: String
    ) -> (score: Int, notes: [String]) {
        let timed = segments.filter { $0.duration > 0.02 }.sorted { $0.timestamp < $1.timestamp }
        guard !timed.isEmpty else {
            return (60, ["Timing was missing, so stress could not be scored."])
        }

        let durations = timed.map(\.duration)
        let mean = durations.reduce(0, +) / Double(durations.count)
        let variance = durations.reduce(0.0) { $0 + pow($1 - mean, 2) } / Double(durations.count)
        let cv = mean > 0 ? sqrt(variance) / mean : 0

        var gaps: [TimeInterval] = []
        if timed.count >= 2 {
            for index in 0..<(timed.count - 1) {
                let gap = timed[index + 1].timestamp - (timed[index].timestamp + timed[index].duration)
                if gap > 0.03 { gaps.append(gap) }
            }
        }
        let longGaps = gaps.filter { $0 > 0.45 }.count

        var score = 76.0
        var notes: [String] = []
        if timed.count >= 4 {
            if cv < 0.12 {
                score -= 26
                notes.append("Stress was flat. Lengthen the important words.")
            } else if cv < 0.18 {
                score -= 10
                notes.append("Stress contrast is weak. Lengthen the main words.")
            } else if cv <= 0.75 {
                score += 10
            } else {
                score -= 8
                notes.append("Stress jumped around. Keep a steadier rhythm.")
            }
        } else {
            score = 68
            notes.append("Use a longer sentence so word stress can be scored.")
        }

        if longGaps >= 2 {
            score -= 14
            notes.append("Pauses broke the phrase. Group words and stress the main ones.")
        }
        if mean < 0.12, timed.count >= 3 {
            score -= 16
            notes.append("Stressed syllables were too short.")
        }

        let functions = functionWords(languageCode)
        let content = timed.filter { !isFunction($0.text, functions: functions) }
        let function = timed.filter { isFunction($0.text, functions: functions) }
        if let contentMean = averageDuration(content), let functionMean = averageDuration(function), functionMean > 0 {
            let ratio = contentMean / functionMean
            if ratio >= 1.2 {
                score += 8
            } else if ratio < 1.0 {
                score -= 14
                notes.append("Important words were shorter than small words. Stress the main words.")
            }
        }

        if languageCode == "ja" || languageCode == "ko" {
            let lengthMarkers = timed.filter { text in
                let value = text.text
                return value.contains("ー") || value.contains("っ") || value.contains("ッ") || value.contains(":")
            }
            if lengthMarkers.contains(where: { $0.duration < 0.16 }) {
                score -= 10
                notes.append("A long vowel or double consonant was too short.")
            }
        }

        return (clamp(score), Array(notes.prefix(3)))
    }

    private static func phoneMismatches(
        in segments: [RecognizedSegment],
        languageCode: String
    ) -> [PhoneMismatch] {
        var found: [PhoneMismatch] = []
        for segment in segments {
            let primary = PhoneEncoder.phones(of: segment.text, language: languageCode)
            guard !primary.isEmpty else { continue }
            for alternative in segment.alternatives {
                let trimmed = alternative.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty || trimmed.compare(segment.text, options: .caseInsensitive) == .orderedSame {
                    continue
                }
                let other = PhoneEncoder.phones(of: trimmed, language: languageCode)
                guard !other.isEmpty else { continue }
                if primary == other { continue }
                if let mismatch = classify(
                    word: segment.text,
                    alternative: trimmed,
                    primary: primary,
                    other: other,
                    languageCode: languageCode
                ) {
                    found.append(mismatch)
                    break
                }
            }
        }
        return found
    }

    private static func classify(
        word: String,
        alternative: String,
        primary: [String],
        other: [String],
        languageCode: String
    ) -> PhoneMismatch? {
        if languageCode == "fr", let detail = frenchFinalConsonant(primary: primary, other: other) {
            return PhoneMismatch(word: word, alternative: alternative, kind: .finalConsonant, detail: detail)
        }
        let pairs = substitutionPairs(primary, other)
        let contrasts = accentContrasts(languageCode)
        for pair in pairs {
            let key = contrastKey(pair.0, pair.1)
            if contrasts.contains(key) {
                let detail = accentDetail(pair.0, pair.1)
                return PhoneMismatch(word: word, alternative: alternative, kind: .accent, detail: detail)
            }
        }
        if !pairs.isEmpty {
            return PhoneMismatch(word: word, alternative: alternative, kind: .unstable, detail: "")
        }
        return nil
    }

    private static func frenchFinalConsonant(primary: [String], other: [String]) -> String? {
        let consonants: Set<String> = ["K", "T", "S", "P", "D", "B", "F", "V", "Z", "G"]
        if primary.count + 1 == other.count, let last = other.last, consonants.contains(last), Array(other.dropLast()) == primary {
            return "the final \(friendly(last)) should usually be silent"
        }
        if other.count + 1 == primary.count, let last = primary.last, consonants.contains(last), Array(primary.dropLast()) == other {
            return "the final \(friendly(last)) should usually be silent"
        }
        return nil
    }

    private static func accentDetail(_ left: String, _ right: String) -> String {
        if left.isEmpty { return "\(friendly(right)) was missing" }
        if right.isEmpty { return "an extra \(friendly(left)) was heard" }
        return "\(friendly(left)) sounded like \(friendly(right))"
    }

    private static func contrastKey(_ left: String, _ right: String) -> String {
        if left.isEmpty { return "\(right)/" }
        if right.isEmpty { return "\(left)/" }
        return [left, right].sorted().joined(separator: "/")
    }

    private static func substitutionPairs(_ primary: [String], _ other: [String]) -> [(String, String)] {
        let left = Array(primary.prefix(32))
        let right = Array(other.prefix(32))
        let n = left.count
        let m = right.count
        if n == 0 || m == 0 { return [] }
        var dp = Array(repeating: Array(repeating: 0, count: m + 1), count: n + 1)
        for i in 0...n { dp[i][0] = i }
        for j in 0...m { dp[0][j] = j }
        for i in 1...n {
            for j in 1...m {
                let cost = left[i - 1] == right[j - 1] ? 0 : 1
                dp[i][j] = min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + cost)
            }
        }
        var pairs: [(String, String)] = []
        var i = n
        var j = m
        while i > 0 || j > 0 {
            if i > 0, j > 0, left[i - 1] == right[j - 1] {
                i -= 1
                j -= 1
            } else if i > 0, j > 0, dp[i][j] == dp[i - 1][j - 1] + 1 {
                pairs.append((left[i - 1], right[j - 1]))
                i -= 1
                j -= 1
            } else if i > 0, dp[i][j] == dp[i - 1][j] + 1 {
                pairs.append((left[i - 1], ""))
                i -= 1
            } else if j > 0 {
                pairs.append(("", right[j - 1]))
                j -= 1
            } else {
                break
            }
        }
        return pairs
    }

    private static func accentContrasts(_ language: String) -> Set<String> {
        switch language {
        case "es":
            return ["B/V", "R/RR", "S/Z", "I/Y", "D/T"]
        case "de":
            return ["CH/SH", "F/V", "V/W", "A/AE", "O/OE", "U/UE"]
        case "fr":
            return ["U/Y", "E/OE", "E/U", "S/Z"]
        case "ja":
            return [":/", "Q/", "S/SH", "L/R", "CH/SH", "SHI/SU", "CHI/TSU", "SHI/CHI", "RA/LA", "SU/TSU"]
        case "ko":
            return ["G/K", "D/T", "B/P", "CH/J", "S/SS", "G/KK", "D/TT", "B/PP", "J/JJ", "L/R", "AE/E", "EO/O"]
        case "cs":
            return ["R/RZ", "S/SH", "C/CH", "A/AA", "E/EE", "I/II"]
        case "fi":
            return ["A/AA", "A/AE", "O/OE", "O/OO", "I/II", "U/UU", "Y/YY"]
        default:
            return ["D/TH", "S/TH", "T/TH", "TH/Z", "V/W", "L/R", "B/V", "R/W"]
        }
    }

    private static func friendly(_ phone: String) -> String {
        switch phone {
        case "TH", "DH": return "th"
        case "SH": return "sh"
        case "CH": return "ch"
        case "RR": return "rolled r"
        case ":": return "vowel length"
        case "Q": return "double consonant"
        case "AE": return "ä"
        case "OE": return "ö"
        case "UE": return "ü"
        case "RZ": return "ř"
        case "AA", "EE", "II", "OO", "UU": return "long vowel"
        default: return phone.lowercased()
        }
    }

    private static func functionWords(_ language: String) -> Set<String> {
        switch language {
        case "es":
            return ["el", "la", "los", "las", "un", "una", "de", "y", "o", "en", "a", "por", "para", "con", "es", "son", "que", "yo", "tu", "mi"]
        case "de":
            return ["der", "die", "das", "ein", "eine", "und", "oder", "aber", "in", "auf", "mit", "ist", "sind", "ich", "du", "sie", "wir"]
        case "fr":
            return ["le", "la", "les", "un", "une", "de", "des", "et", "ou", "mais", "en", "au", "aux", "avec", "est", "je", "tu", "il", "elle"]
        case "ja":
            return ["は", "が", "を", "に", "で", "と", "も", "の", "です", "ます", "か"]
        case "ko":
            return ["은", "는", "이", "가", "을", "를", "에", "의", "도", "요"]
        case "cs":
            return ["a", "i", "v", "ve", "na", "do", "je", "se", "to", "já"]
        case "fi":
            return ["ja", "on", "ei", "se", "ole", "minä", "sinä", "hän"]
        default:
            return ["the", "a", "an", "of", "to", "and", "or", "but", "in", "on", "at", "for", "with", "is", "are", "was", "were", "be", "it", "this", "that", "my", "your", "i", "you", "he", "she", "we", "they"]
        }
    }

    private static func isFunction(_ text: String, functions: Set<String>) -> Bool {
        let token = text.lowercased().trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        return functions.contains(token) || functions.contains(text.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private static func averageDuration(_ segments: [RecognizedSegment]) -> Double? {
        guard !segments.isEmpty else { return nil }
        return segments.map(\.duration).reduce(0, +) / Double(segments.count)
    }

    private static func clamp(_ value: Double) -> Int {
        Int(min(100, max(0, value)).rounded())
    }
}

private struct PhoneMismatch {
    enum Kind { case unstable, accent, finalConsonant }
    let word: String
    let alternative: String
    let kind: Kind
    let detail: String
}

private enum PhoneEncoder {
    static func phones(of word: String, language: String) -> [String] {
        if language == "ja", word.unicodeScalars.contains(where: { ($0.value >= 0x3040 && $0.value <= 0x30FF) || $0.value == 0x30FC }) {
            return kanaPhones(word)
        }
        if language == "ko", word.unicodeScalars.contains(where: { $0.value >= 0xAC00 && $0.value <= 0xD7A3 }) {
            return hangulPhones(word)
        }
        return latinPhones(word, language: language)
    }

    private static func latinPhones(_ word: String, language: String) -> [String] {
        let rules = latinRules(language)
        let chars = Array(word.lowercased())
        var index = 0
        var phones: [String] = []
        while index < chars.count {
            if !chars[index].isLetter, !chars[index].isNumber {
                index += 1
                continue
            }
            var matched = false
            for rule in rules where index + rule.0.count <= chars.count {
                let slice = String(chars[index..<(index + rule.0.count)])
                if slice == rule.0 {
                    if !rule.1.isEmpty { phones.append(rule.1) }
                    index += rule.0.count
                    matched = true
                    break
                }
            }
            if !matched {
                phones.append(String(chars[index]).uppercased())
                index += 1
            }
        }
        return phones
    }

    private static func latinRules(_ language: String) -> [(String, String)] {
        var rules: [(String, String)]
        switch language {
        case "es":
            rules = [("ch", "CH"), ("ll", "Y"), ("qu", "K"), ("rr", "RR"), ("ñ", "NY"), ("ce", "SE"), ("ci", "SI"), ("ge", "XE"), ("gi", "XI"), ("h", ""), ("v", "V"), ("b", "B"), ("z", "S"), ("j", "X"), ("c", "K")]
        case "de":
            rules = [("sch", "SH"), ("ch", "CH"), ("ck", "K"), ("tz", "TS"), ("dsch", "J"), ("ß", "S"), ("ä", "AE"), ("ö", "OE"), ("ü", "UE"), ("ie", "I"), ("ei", "AI"), ("eu", "OY"), ("w", "V"), ("v", "F"), ("z", "TS")]
        case "fr":
            rules = [("eau", "O"), ("au", "O"), ("ou", "U"), ("ai", "E"), ("ei", "E"), ("eu", "OE"), ("ch", "SH"), ("gn", "NY"), ("ph", "F"), ("ç", "S"), ("é", "E"), ("è", "E"), ("ê", "E"), ("ë", "E"), ("à", "A"), ("ù", "Y"), ("û", "Y"), ("ô", "O"), ("œ", "OE"), ("qu", "K"), ("u", "Y")]
        case "cs":
            rules = [("ch", "X"), ("dž", "J"), ("ě", "YE"), ("ř", "RZ"), ("š", "SH"), ("č", "CH"), ("ž", "ZH"), ("ň", "NY"), ("ť", "TJ"), ("ď", "DJ"), ("ů", "U"), ("á", "AA"), ("é", "EE"), ("í", "II"), ("ó", "OO"), ("ú", "UU"), ("ý", "II")]
        case "fi":
            rules = [("ää", "AEAE"), ("aa", "AA"), ("öö", "OEOE"), ("oo", "OO"), ("ii", "II"), ("uu", "UU"), ("yy", "YY"), ("ä", "AE"), ("ö", "OE"), ("y", "Y")]
        default:
            rules = [("th", "TH"), ("sh", "SH"), ("ch", "CH"), ("ng", "NG"), ("ph", "F"), ("wh", "W"), ("ck", "K"), ("qu", "KW")]
        }
        return rules.sorted { $0.0.count > $1.0.count }
    }

    private static func kanaPhones(_ raw: String) -> [String] {
        let chars = Array(toHiragana(raw))
        var index = 0
        var phones: [String] = []
        while index < chars.count {
            let character = chars[index]
            if character == "っ" {
                phones.append("Q")
                index += 1
                continue
            }
            if character == "ー" {
                phones.append(":")
                index += 1
                continue
            }
            if index + 1 < chars.count {
                let pair = String(chars[index...index + 1])
                if let phone = kanaMora[pair] {
                    phones.append(phone)
                    index += 2
                    continue
                }
            }
            let one = String(character)
            if let phone = kanaMora[one] {
                phones.append(phone)
            } else if character.isLetter {
                phones.append(one.uppercased())
            }
            index += 1
        }
        return phones
    }

    private static func toHiragana(_ text: String) -> String {
        String(text.map { character in
            guard let value = character.unicodeScalars.first?.value,
                  value >= 0x30A1, value <= 0x30F6,
                  let scalar = UnicodeScalar(value - 0x60) else { return character }
            return Character(scalar)
        })
    }

    private static func hangulPhones(_ text: String) -> [String] {
        let initials = ["G", "KK", "N", "D", "TT", "R", "M", "B", "PP", "S", "SS", "", "J", "JJ", "CH", "K", "T", "P", "H"]
        let medials = ["A", "AE", "YA", "YAE", "EO", "E", "YEO", "YE", "O", "WA", "WAE", "OE", "YO", "U", "WO", "WE", "WI", "YU", "EU", "UI", "I"]
        let finals = ["", "G", "KK", "GS", "N", "NJ", "NH", "D", "L", "LG", "LM", "LB", "LS", "LT", "LP", "LH", "M", "B", "BS", "S", "SS", "NG", "J", "CH", "K", "T", "P", "H"]
        var phones: [String] = []
        for scalar in text.unicodeScalars {
            let value = scalar.value
            guard value >= 0xAC00, value <= 0xD7A3 else { continue }
            let index = Int(value - 0xAC00)
            let lead = index / (21 * 28)
            let vowel = (index % (21 * 28)) / 28
            let tail = index % 28
            if initials.indices.contains(lead), !initials[lead].isEmpty { phones.append(initials[lead]) }
            if medials.indices.contains(vowel) { phones.append(medials[vowel]) }
            if finals.indices.contains(tail), !finals[tail].isEmpty { phones.append(finals[tail]) }
        }
        return phones
    }

    private static let kanaMora: [String: String] = [
        "あ": "A", "い": "I", "う": "U", "え": "E", "お": "O",
        "か": "KA", "き": "KI", "く": "KU", "け": "KE", "こ": "KO",
        "さ": "SA", "し": "SHI", "す": "SU", "せ": "SE", "そ": "SO",
        "た": "TA", "ち": "CHI", "つ": "TSU", "て": "TE", "と": "TO",
        "な": "NA", "に": "NI", "ぬ": "NU", "ね": "NE", "の": "NO",
        "は": "HA", "ひ": "HI", "ふ": "FU", "へ": "HE", "ほ": "HO",
        "ま": "MA", "み": "MI", "む": "MU", "め": "ME", "も": "MO",
        "や": "YA", "ゆ": "YU", "よ": "YO",
        "ら": "RA", "り": "RI", "る": "RU", "れ": "RE", "ろ": "RO",
        "わ": "WA", "を": "O", "ん": "N",
        "が": "GA", "ぎ": "GI", "ぐ": "GU", "げ": "GE", "ご": "GO",
        "ざ": "ZA", "じ": "JI", "ず": "ZU", "ぜ": "ZE", "ぞ": "ZO",
        "だ": "DA", "ぢ": "JI", "づ": "ZU", "で": "DE", "ど": "DO",
        "ば": "BA", "び": "BI", "ぶ": "BU", "べ": "BE", "ぼ": "BO",
        "ぱ": "PA", "ぴ": "PI", "ぷ": "PU", "ぺ": "PE", "ぽ": "PO",
        "きゃ": "KYA", "きゅ": "KYU", "きょ": "KYO",
        "しゃ": "SHA", "しゅ": "SHU", "しょ": "SHO",
        "ちゃ": "CHA", "ちゅ": "CHU", "ちょ": "CHO",
        "にゃ": "NYA", "にゅ": "NYU", "にょ": "NYO",
        "ひゃ": "HYA", "ひゅ": "HYU", "ひょ": "HYO",
        "みゃ": "MYA", "みゅ": "MYU", "みょ": "MYO",
        "りゃ": "RYA", "りゅ": "RYU", "りょ": "RYO",
        "ぎゃ": "GYA", "ぎゅ": "GYU", "ぎょ": "GYO",
        "じゃ": "JA", "じゅ": "JU", "じょ": "JO",
        "びゃ": "BYA", "びゅ": "BYU", "びょ": "BYO",
        "ぴゃ": "PYA", "ぴゅ": "PYU", "ぴょ": "PYO"
    ]
}
