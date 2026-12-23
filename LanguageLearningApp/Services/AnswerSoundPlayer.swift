import AVFoundation
import Foundation

/// Plays the lesson feedback sounds for a checked answer.
@MainActor
final class AnswerSoundPlayer {
    static let shared = AnswerSoundPlayer()

    private var player: AVAudioPlayer?
    private var generation = 0

    private init() {}

    func playCorrect(then: (() -> Void)? = nil) {
        play(resource: "correct-answer", ext: "mp3", then: then)
    }

    func playWrong() {
        play(resource: "wrong-answer", ext: "wav", then: nil)
    }

    func playStagePass() {
        play(resource: "stage-pass", ext: "wav", then: nil)
    }

    func playStreak() {
        play(resource: "streak", ext: "wav", then: nil)
    }

    func playChestOpen() {
        play(resource: "chest-open", ext: "wav", then: nil)
    }

    func playHeartGain() {
        play(resource: "heart-gain", ext: "wav", then: nil)
    }

    func playHeartLoss() {
        play(resource: "heart-loss", ext: "wav", then: nil)
    }

    func playGoal() {
        play(resource: "goal", ext: "wav", then: nil)
    }

    func playWalk() {
        play(resource: "walk", ext: "wav", then: nil)
    }

    func playFlag() {
        play(resource: "flag", ext: "wav", then: nil)
    }

    func stop() {
        generation += 1
        player?.stop()
        player = nil
    }

    private func play(resource: String, ext: String, then: (() -> Void)?) {
        generation += 1
        let id = generation
        player?.stop()

        guard let url = soundURL(resource: resource, ext: ext) else {
            then?()
            return
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
            let next = try AVAudioPlayer(contentsOf: url)
            next.prepareToPlay()
            next.play()
            player = next
            guard let then else { return }
            let delay = max(next.duration, 0.2)
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                guard id == self.generation else { return }
                then()
            }
        } catch {
            then?()
        }
    }

    private func soundURL(resource: String, ext: String) -> URL? {
        Bundle.main.url(forResource: resource, withExtension: ext, subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: resource, withExtension: ext)
    }
}
