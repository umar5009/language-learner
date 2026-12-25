import Foundation
import Speech
import AVFoundation

/// One recognized word or phrase, with the acoustic cues used for pronunciation.
struct RecognizedSegment: Equatable {
    var text: String
    var confidence: Float
    var timestamp: TimeInterval
    var duration: TimeInterval
    var alternatives: [String]
}

/// Transcript plus timing, confidence, and competing hypotheses from the recognizer.
struct SpeechSample: Equatable {
    var transcript: String
    var segments: [RecognizedSegment]

    static let empty = SpeechSample(transcript: "", segments: [])
}

/// On-device speech recognition for speaking exams.
@MainActor
final class SpeechPracticeEngine: ObservableObject {
    @Published var transcript = ""
    @Published var isRecording = false
    @Published var authorizationError: String?
    @Published var accuracyPercent: Int?
    /// Frozen when recording stops, including confidence and timing for each heard word.
    @Published private(set) var lastSample: SpeechSample = .empty

    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var pendingSample: SpeechSample = .empty
    private var captureGeneration = 0
    private var courseId = "ielts_english"

    func configure(courseId: String) {
        self.courseId = courseId
        let locale = VoiceCoach.shared.speechLocale(forCourseId: courseId)
        recognizer = SFSpeechRecognizer(locale: locale) ?? SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    }

    /// Stops the current capture and clears every heard word so the next sentence starts empty.
    func reset() {
        stop()
        transcript = ""
        pendingSample = .empty
        lastSample = .empty
        accuracyPercent = nil
        configure(courseId: courseId)
    }

    func requestPermissions() async -> Bool {
        let speechOk: Bool = await withCheckedContinuation { cont in
            SFSpeechRecognizer.requestAuthorization { status in
                cont.resume(returning: status == .authorized)
            }
        }
        guard speechOk else {
            authorizationError = "speech"
            return false
        }

        let micOk: Bool = await withCheckedContinuation { cont in
            AVAudioSession.sharedInstance().requestRecordPermission { cont.resume(returning: $0) }
        }
        if !micOk {
            authorizationError = "mic"
            return false
        }
        authorizationError = nil
        return true
    }

    func start(autoStopOnFinal: Bool = true) throws {
        stop()
        transcript = ""
        pendingSample = .empty
        lastSample = .empty
        configure(courseId: courseId)
        guard let recognizer, recognizer.isAvailable else {
            throw NSError(domain: "SpeechPractice", code: 1, userInfo: [NSLocalizedDescriptionKey: "Recognizer unavailable"])
        }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .duckOthers])
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        // On-device recognition is often unavailable for exam locales (e.g. en-GB) and fails immediately.
        request.requiresOnDeviceRecognition = false
        self.request = request

        let input = audioEngine.inputNode
        var format = input.outputFormat(forBus: 0)
        if format.sampleRate == 0 || format.channelCount == 0 {
            format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)
                ?? format
        }
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRecording = true
        transcript = ""
        pendingSample = .empty
        lastSample = .empty
        captureGeneration += 1
        let generation = captureGeneration

        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                guard let self, generation == self.captureGeneration else { return }
                if let result {
                    let sample = self.capture(result.bestTranscription)
                    self.pendingSample = sample
                    self.transcript = sample.transcript
                }
                if error != nil {
                    self.stopRecordingEngine()
                    return
                }
                if autoStopOnFinal, result?.isFinal == true {
                    self.stopRecordingEngine()
                }
            }
        }
    }

    /// Ends capture but keeps the latest transcript and acoustic segments.
    func stop() {
        if pendingSample.transcript.isEmpty, !transcript.isEmpty {
            pendingSample.transcript = transcript
        }
        lastSample = pendingSample
        captureGeneration += 1
        stopRecordingEngine()
        task?.cancel()
        task = nil
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func capture(_ transcription: SFTranscription) -> SpeechSample {
        SpeechSample(
            transcript: transcription.formattedString,
            segments: transcription.segments.map { segment in
                RecognizedSegment(
                    text: segment.substring,
                    confidence: segment.confidence,
                    timestamp: segment.timestamp,
                    duration: segment.duration,
                    alternatives: Array(segment.alternativeSubstrings.prefix(3))
                )
            }
        )
    }

    private func stopRecordingEngine() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        isRecording = false
    }

    /// Compares spoken text to expected target-language line; returns 0…100.
    func score(against expected: String) -> Int {
        let score = Self.similarity(transcript, expected)
        accuracyPercent = score
        return score
    }

    nonisolated static func similarity(_ a: String, _ b: String) -> Int {
        let left = normalize(a)
        let right = normalize(b)
        guard !left.isEmpty, !right.isEmpty else { return 0 }
        if left == right { return 100 }

        let leftTokens = Set(left.split(separator: " ").map(String.init))
        let rightTokens = Set(right.split(separator: " ").map(String.init))
        let intersection = leftTokens.intersection(rightTokens).count
        let union = leftTokens.union(rightTokens).count
        let jaccard = union == 0 ? 0.0 : Double(intersection) / Double(union)

        let distance = levenshtein(left, right)
        let maxLen = max(left.count, right.count)
        let edit = maxLen == 0 ? 1.0 : 1.0 - (Double(distance) / Double(maxLen))

        let combined = (jaccard * 0.55) + (edit * 0.45)
        return Int((combined * 100).rounded())
    }

    nonisolated private static func normalize(_ s: String) -> String {
        s.lowercased()
            .folding(options: .diacriticInsensitive, locale: .current)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    nonisolated private static func levenshtein(_ a: String, _ b: String) -> Int {
        let aChars = Array(a)
        let bChars = Array(b)
        var prev = Array(0...bChars.count)
        var cur = Array(repeating: 0, count: bChars.count + 1)
        for i in 1...aChars.count {
            cur[0] = i
            for j in 1...bChars.count {
                let cost = aChars[i - 1] == bChars[j - 1] ? 0 : 1
                cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost)
            }
            prev = cur
        }
        return prev[bChars.count]
    }
}
