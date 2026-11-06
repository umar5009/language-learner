import Foundation

/// On-device examiner that answers and follows up before it moves to another lesson prompt.
enum ConversationCoach {
    struct Move {
        let utterance: String
        let modelAnswer: String
        let anchor: String?
        let endsConversation: Bool
    }

    struct Session {
        let courseId: String
        let level: String
        let weekTitle: String
        let prompts: [SpeakingInterviewPrompt]
        let vocabulary: [VocabItem]
        let maxUserTurns: Int

        private var userTurns = 0
        private var seedIndex = 0
        private var phase: Phase = .awaitingFollowUp
        private var anchor = ""
        private var shortStreak = 0
        private var usedAnchors: Set<String> = []
        private var activeModel = ""

        private enum Phase {
            case awaitingFollowUp
            case elaborating
        }

        init(courseId: String, level: String, weekTitle: String, prompts: [SpeakingInterviewPrompt], vocabulary: [VocabItem]) {
            self.courseId = courseId
            self.level = level
            self.weekTitle = weekTitle
            self.prompts = prompts
            self.vocabulary = vocabulary
            self.maxUserTurns = min(6, max(4, prompts.count + 1))
        }

        private var lang: String { GrammarCoach.languageCode(forCourseId: courseId) }

        mutating func opening() -> Move {
            let prompt = prompts.first
            let question = prompt?.examinerQuestion ?? weekTitle
            let model = prompt?.modelAnswer ?? ""
            activeModel = model
            seedIndex = prompts.isEmpty ? 0 : 1
            phase = .awaitingFollowUp
            let line = "\(greeting(weekTitle: spokenTitle(weekTitle))) \(question)"
            return Move(utterance: line, modelAnswer: model, anchor: nil, endsConversation: false)
        }

        mutating func reply(to answer: String) -> Move {
            userTurns += 1
            if userTurns >= maxUserTurns {
                return closing()
            }

            let trimmed = answer.trimmingCharacters(in: .whitespacesAndNewlines)
            if isShort(trimmed), shortStreak < 1 {
                shortStreak += 1
                return Move(
                    utterance: expandPrompt(),
                    modelAnswer: activeModel,
                    anchor: anchor.isEmpty ? nil : anchor,
                    endsConversation: false
                )
            }
            shortStreak = 0

            if isQuestion(trimmed), contentTokens(trimmed).count >= 2 || trimmed.count >= 8 {
                let sentence = bestLessonSentence(for: trimmed)
                let spoken = answerBack(sentence: sentence)
                let nextAnchor = pickAnchor(from: sentence ?? trimmed, consuming: true)
                if let nextAnchor { anchor = nextAnchor }
                phase = .elaborating
                let model = sentence ?? activeModel
                activeModel = model
                return Move(utterance: spoken, modelAnswer: model, anchor: nextAnchor, endsConversation: false)
            }

            switch phase {
            case .awaitingFollowUp:
                if let word = pickAnchor(from: trimmed, consuming: true) {
                    anchor = word
                    phase = .elaborating
                    let model = model(for: word)
                    activeModel = model
                    return Move(
                        utterance: followUp(word, variant: userTurns),
                        modelAnswer: model,
                        anchor: word,
                        endsConversation: false
                    )
                }
                phase = .elaborating
                return Move(
                    utterance: genericFollowUp(),
                    modelAnswer: activeModel,
                    anchor: nil,
                    endsConversation: false
                )
            case .elaborating:
                let heard = pickAnchor(from: trimmed, consuming: true)
                if let heard { anchor = heard }
                return pivot(after: trimmed)
            }
        }

        private mutating func pivot(after answer: String) -> Move {
            phase = .awaitingFollowUp
            while seedIndex < prompts.count {
                let prompt = prompts[seedIndex]
                seedIndex += 1
                if SpeechPracticeEngine.similarity(answer, prompt.examinerQuestion) > 70 { continue }
                if SpeechPracticeEngine.similarity(answer, prompt.modelAnswer) > 78 { continue }
                activeModel = prompt.modelAnswer
                anchor = ""
                let line = "\(acknowledgement(variant: userTurns)) \(prompt.examinerQuestion)"
                return Move(utterance: line, modelAnswer: prompt.modelAnswer, anchor: nil, endsConversation: false)
            }
            return closing()
        }

        private func closing() -> Move {
            Move(
                utterance: InterviewEvaluator.bridgePhrase(courseId: courseId, isLast: true),
                modelAnswer: activeModel,
                anchor: nil,
                endsConversation: true
            )
        }

        private func model(for word: String) -> String {
            if let example = vocabularyExample(containing: word), !example.isEmpty { return example }
            if seedIndex > 0, seedIndex - 1 < prompts.count, !prompts[seedIndex - 1].modelAnswer.isEmpty {
                return prompts[seedIndex - 1].modelAnswer
            }
            return activeModel.isEmpty ? word : activeModel
        }

        private func vocabularyExample(containing word: String) -> String? {
            let key = Self.normalize(word)
            for item in vocabulary {
                let head = Self.headword(item.word)
                if Self.normalize(head) == key || item.example.localizedCaseInsensitiveContains(word) || head.contains(word) {
                    if !item.example.isEmpty { return item.example }
                }
            }
            return nil
        }

        private func bestLessonSentence(for answer: String) -> String? {
            let candidates = vocabulary.map(\.example) + prompts.map(\.modelAnswer)
            var bestScore = 0
            var best = ""
            for sentence in candidates where !sentence.isEmpty {
                let score = overlap(answer, sentence)
                if score > bestScore {
                    bestScore = score
                    best = sentence
                }
            }
            return bestScore > 0 ? best : nil
        }

        private func overlap(_ answer: String, _ sentence: String) -> Int {
            let left = Set(contentTokens(answer).map(Self.normalize))
            let right = Set(contentTokens(sentence).map(Self.normalize))
            var score = left.intersection(right).count
            for item in vocabulary {
                let head = Self.headword(item.word)
                if head.count >= 2, answer.contains(head), sentence.contains(head) {
                    score += 2
                }
            }
            return score
        }

        private func anchorCandidate(in text: String) -> String? {
            let vocabHits = vocabulary.map { Self.headword($0.word) }.filter { candidate in
                candidate.count >= 2 && text.contains(candidate) && !usedAnchors.contains(Self.normalize(candidate))
            }
            if let hit = vocabHits.max(by: { $0.count < $1.count }) {
                return hit
            }
            let stops = Self.stopwords(lang)
            let tokens = contentTokens(text).filter { token in
                let key = Self.normalize(token)
                if lang == "ja" || lang == "ko", key.count > 12 { return false }
                return key.count >= 3 && !stops.contains(key) && !usedAnchors.contains(key)
            }
            return tokens.max(by: { $0.count < $1.count })
        }

        private mutating func pickAnchor(from text: String, consuming: Bool) -> String? {
            guard let hit = anchorCandidate(in: text) else { return nil }
            if consuming { usedAnchors.insert(Self.normalize(hit)) }
            return hit
        }

        private func contentTokens(_ text: String) -> [String] {
            text.components(separatedBy: Self.tokenCharacters.inverted)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { $0.count >= 2 }
        }

        private func isShort(_ text: String) -> Bool {
            if text.isEmpty { return true }
            if anchorCandidate(in: text) != nil {
                if lang == "ja" || lang == "ko" { return text.filter(\.isLetter).count < 2 }
                return contentTokens(text).count < 2
            }
            if lang == "ja" || lang == "ko" {
                return text.filter { $0.isLetter || $0.isNumber }.count < 4
            }
            return contentTokens(text).count < 2
        }

        private func isQuestion(_ text: String) -> Bool {
            if text.contains("?") || text.contains("？") { return true }
            let lower = text.lowercased()
            if lang == "ja" || lang == "ko" {
                return Self.questionMarkers(lang).contains { text.contains($0) }
            }
            return Self.questionMarkers(lang).contains { lower.hasPrefix($0) }
        }

        private func spokenTitle(_ title: String) -> String {
            guard let paren = title.firstIndex(of: "(") else { return title }
            let trimmed = title[..<paren].trimmingCharacters(in: .whitespaces)
            return trimmed.isEmpty ? title : trimmed
        }

        private func greeting(weekTitle: String) -> String {
            switch lang {
            case "es": return "Hola. Nivel \(level). Hablemos de \(weekTitle)."
            case "de": return "Hallo. Niveau \(level). Sprechen wir über \(weekTitle)."
            case "fr": return "Bonjour. Niveau \(level). Parlons de \(weekTitle)."
            case "ja": return "こんにちは。レベルは\(level)です。\(weekTitle)について話しましょう。"
            case "ko": return "안녕하세요. 레벨은 \(level)입니다. \(weekTitle)에 대해 이야기해 봅시다."
            case "cs": return "Dobrý den. Úroveň \(level). Pojďme si povídat o tématu \(weekTitle)."
            case "fi": return "Hei. Taso \(level). Puhutaan aiheesta \(weekTitle)."
            default: return "Hello. This is \(level). Let's talk about \(weekTitle)."
            }
        }

        private func acknowledgement(variant: Int) -> String {
            let lines: [String]
            switch lang {
            case "es": lines = ["Entiendo.", "Gracias, está claro.", "Bien.", "Te sigo."]
            case "de": lines = ["Verstehe.", "Danke, das ist klar.", "Gut.", "Ich folge Ihnen."]
            case "fr": lines = ["Je vois.", "Merci, c’est clair.", "Bien.", "Je vous suis."]
            case "ja": lines = ["なるほど。", "ありがとう。よく分かりました。", "いいですね。", "続きを聞きたいです。"]
            case "ko": lines = ["알겠습니다.", "감사합니다. 분명해요.", "좋아요.", "계속 듣고 있어요."]
            case "cs": lines = ["Rozumím.", "Děkuji, to je jasné.", "Dobře.", "Sleduji vás."]
            case "fi": lines = ["Selvä.", "Kiitos, se on selvää.", "Hyvä.", "Seuraan."]
            default: lines = ["I see.", "Thanks, that’s clear.", "Good.", "I’m with you."]
            }
            return lines[variant % lines.count]
        }

        private func followUp(_ word: String, variant: Int) -> String {
            let lines: [String]
            switch lang {
            case "es":
                lines = [
                    "Has mencionado \(word). ¿Puedes contarme más?",
                    "Interesante, \(word). ¿Por qué es importante para ti?",
                    "Sobre \(word), ¿puedes dar un ejemplo?"
                ]
            case "de":
                lines = [
                    "Sie haben \(word) erwähnt. Können Sie mehr darüber sagen?",
                    "Interessant, \(word). Warum ist das wichtig für Sie?",
                    "Zu \(word): können Sie ein Beispiel geben?"
                ]
            case "fr":
                lines = [
                    "Vous avez parlé de \(word). Pouvez-vous en dire plus ?",
                    "Intéressant, \(word). Pourquoi est-ce important pour vous ?",
                    "À propos de \(word), pouvez-vous donner un exemple ?"
                ]
            case "ja":
                lines = [
                    "「\(word)」と言いましたね。もう少し教えてください。",
                    "\(word)はなぜ大切ですか。",
                    "\(word)について例を一つください。"
                ]
            case "ko":
                lines = [
                    "\(word)라고 하셨네요. 좀 더 말해 주세요.",
                    "\(word)는 왜 중요한가요?",
                    "\(word)에 대한 예를 하나 들어 주세요."
                ]
            case "cs":
                lines = [
                    "Zmínil/a jste \(word). Můžete o tom říct víc?",
                    "Zajímavé, \(word). Proč je to pro vás důležité?",
                    "K \(word): můžete dát příklad?"
                ]
            case "fi":
                lines = [
                    "Mainitsit sanan \(word). Kerro siitä lisää.",
                    "Mielenkiintoista, \(word). Miksi se on sinulle tärkeää?",
                    "Anna esimerkki aiheesta \(word)."
                ]
            default:
                lines = [
                    "You mentioned \(word). Can you tell me more about that?",
                    "Interesting — why does \(word) matter to you?",
                    "Give me an example about \(word)."
                ]
            }
            return lines[variant % lines.count]
        }

        private func genericFollowUp() -> String {
            switch lang {
            case "es": return "Cuéntame un detalle de tu propia experiencia."
            case "de": return "Erzählen Sie ein Detail aus Ihrer eigenen Erfahrung."
            case "fr": return "Ajoutez un détail de votre propre expérience."
            case "ja": return "あなたの経験から、もう少し詳しく話してください。"
            case "ko": return "본인 경험에서 조금 더 자세히 말해 주세요."
            case "cs": return "Řekněte nějaký detail z vlastní zkušenosti."
            case "fi": return "Kerro yksi yksityiskohta omasta kokemuksestasi."
            default: return "Add a detail from your own experience."
            }
        }

        private func expandPrompt() -> String {
            switch lang {
            case "es": return "¿Puedes decir un poco más, con una razón o un ejemplo?"
            case "de": return "Können Sie das etwas genauer sagen, mit einem Grund oder einem Beispiel?"
            case "fr": return "Pouvez-vous en dire un peu plus, avec une raison ou un exemple ?"
            case "ja": return "理由や例を加えて、もう少し話してください。"
            case "ko": return "이유나 예를 더해서 조금 더 말해 주세요."
            case "cs": return "Můžete to říct trochu podrobněji, s důvodem nebo příkladem?"
            case "fi": return "Voitko kertoa hieman lisää, syyn tai esimerkin kanssa?"
            default: return "Could you say a little more, with a reason or an example?"
            }
        }

        private func answerBack(sentence: String?) -> String {
            let opinion = opinionPrompt()
            let body: String
            if let sentence, !sentence.isEmpty {
                body = sentence
            } else {
                body = lessonFallback()
            }
            switch lang {
            case "es": return "Buena pregunta. \(body) \(opinion)"
            case "de": return "Gute Frage. \(body) \(opinion)"
            case "fr": return "Bonne question. \(body) \(opinion)"
            case "ja": return "いい質問です。\(body) \(opinion)"
            case "ko": return "좋은 질문이에요. \(body) \(opinion)"
            case "cs": return "Dobrá otázka. \(body) \(opinion)"
            case "fi": return "Hyvä kysymys. \(body) \(opinion)"
            default: return "Good question. \(body) \(opinion)"
            }
        }

        private func lessonFallback() -> String {
            let title = spokenTitle(weekTitle)
            switch lang {
            case "es": return "En esta lección hablamos de \(title)."
            case "de": return "In dieser Lektion geht es um \(title)."
            case "fr": return "Dans cette leçon, nous parlons de \(title)."
            case "ja": return "この課のテーマは\(title)です。"
            case "ko": return "이번 주의 주제는 \(title)입니다."
            case "cs": return "V této lekci mluvíme o tématu \(title)."
            case "fi": return "Tällä tunnilla aiheena on \(title)."
            default: return "This week we are talking about \(title)."
            }
        }

        private func opinionPrompt() -> String {
            switch lang {
            case "es": return "¿Y tú qué piensas?"
            case "de": return "Und was meinen Sie?"
            case "fr": return "Et vous, qu’en pensez-vous ?"
            case "ja": return "あなたはどう思いますか。"
            case "ko": return "당신은 어떻게 생각하세요?"
            case "cs": return "A co si o tom myslíte?"
            case "fi": return "Mitä mieltä sinä olet?"
            default: return "What do you think about that?"
            }
        }

        private static func headword(_ word: String) -> String {
            guard let paren = word.firstIndex(of: "(") else {
                return word.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            return word[..<paren].trimmingCharacters(in: .whitespacesAndNewlines)
        }

        private static func normalize(_ text: String) -> String {
            text.lowercased().folding(options: .diacriticInsensitive, locale: .current)
        }

        private static func stopwords(_ lang: String) -> Set<String> {
            switch lang {
            case "es":
                return ["que", "como", "donde", "cuando", "para", "porque", "esto", "esta", "este", "muy", "mas", "con", "una", "uno", "los", "las", "del", "por"]
            case "de":
                return ["und", "oder", "aber", "dass", "nicht", "ich", "sie", "wir", "ein", "eine", "der", "die", "das", "mit", "ist"]
            case "fr":
                return ["que", "qui", "dans", "pour", "avec", "une", "des", "les", "est", "pas", "vous", "nous", "mais"]
            case "cs":
                return ["ale", "tak", "jako", "jsem", "jsme", "toto", "tento", "proc", "kde"]
            case "fi":
                return ["ja", "on", "ei", "ole", "etta", "kun", "mita", "mina", "sina"]
            default:
                return ["the", "and", "that", "this", "with", "have", "what", "when", "where", "your", "from", "about", "just", "because", "they", "them", "was", "were", "are", "you"]
            }
        }

        private static func questionMarkers(_ lang: String) -> [String] {
            switch lang {
            case "es": return ["qué", "cómo", "dónde", "por qué", "cuál", "cuándo"]
            case "de": return ["was ", "warum", "wie ", "wo ", "wann", "wer "]
            case "fr": return ["qu'est", "qu’est", "comment", "pourquoi", "où ", "quand", "qui "]
            case "ja": return ["何", "なぜ", "どう", "どこ", "いつ", "誰"]
            case "ko": return ["무엇", "왜", "어떻게", "어디", "언제", "누구"]
            case "cs": return ["co ", "proč", "jak ", "kde", "kdy", "kdo"]
            case "fi": return ["mikä", "miksi", "miten", "missä", "milloin", "kuka"]
            default: return ["what ", "why ", "how ", "where ", "when ", "who ", "can you", "do you", "could you"]
            }
        }

        private static let tokenCharacters: CharacterSet = {
            var set = CharacterSet.alphanumerics
            if let start = UnicodeScalar(0x3040), let end = UnicodeScalar(0x30FF) {
                set.insert(charactersIn: start...end)
            }
            if let start = UnicodeScalar(0x4E00), let end = UnicodeScalar(0x9FFF) {
                set.insert(charactersIn: start...end)
            }
            if let start = UnicodeScalar(0xAC00), let end = UnicodeScalar(0xD7A3) {
                set.insert(charactersIn: start...end)
            }
            return set
        }()
    }
}
