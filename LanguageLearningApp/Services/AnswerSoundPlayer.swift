import AVFoundation
import Foundation

/// Plays the lesson feedback sounds for a checked answer.
@MainActor
final class AnswerSoundPlayer {
    static let shared = AnswerSoundPlayer()

    private var player: AVAudioPlayer?
    private var correctPlayer: AVAudioPlayer?
    private var clickPlayer: AVAudioPlayer?
    private var movePlayer: AVAudioPlayer?
    private var chestPlayer: AVAudioPlayer?
    private var streakPlayer: AVAudioPlayer?
    private var generation = 0
    private var correctGeneration = 0

    private init() {}

    func playCorrect(then: (() -> Void)? = nil) {
        correctGeneration += 1
        let id = correctGeneration
        player?.stop()
        player = nil
        correctPlayer?.stop()

        guard let url = soundURL(resource: "correct-answer", ext: "mp3") else {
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
            correctPlayer = next
            guard let then else { return }
            let delay = max(next.duration, 0.2)
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                guard id == self.correctGeneration else { return }
                then()
            }
        } catch {
            correctPlayer = nil
            then?()
        }
    }

    func playSelectClick() {
        clickPlayer?.stop()
        guard let url = soundURL(resource: "select-click", ext: "wav") else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
            let next = try AVAudioPlayer(contentsOf: url)
            next.prepareToPlay()
            next.play()
            clickPlayer = next
        } catch {
            clickPlayer = nil
        }
    }

    func playWrong() {
        correctGeneration += 1
        correctPlayer?.stop()
        correctPlayer = nil
        play(resource: "wrong-answer", ext: "wav", then: nil)
    }

    func playStagePass() {
        play(resource: "stage-complete", ext: "mp3", then: nil)
    }

    func playStreak() {
        streakPlayer?.stop()
        guard let url = soundURL(resource: "streak", ext: "wav") else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
            let next = try AVAudioPlayer(contentsOf: url)
            next.prepareToPlay()
            next.play()
            streakPlayer = next
        } catch {
            streakPlayer = nil
        }
    }

    func playChestOpen() {
        chestPlayer?.stop()
        guard let url = soundURL(resource: "chest-gem-sound", ext: "wav") else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
            let next = try AVAudioPlayer(contentsOf: url)
            next.prepareToPlay()
            next.play()
            chestPlayer = next
        } catch {
            chestPlayer = nil
        }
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
        movePlayer?.stop()
        guard let url = soundURL(resource: "move-to-next-location", ext: "mp3") else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.duckOthers])
            try session.setActive(true)
            let next = try AVAudioPlayer(contentsOf: url)
            next.prepareToPlay()
            next.play()
            movePlayer = next
        } catch {
            movePlayer = nil
        }
    }

    var isPlayingMove: Bool {
        movePlayer?.isPlaying == true
    }

    func playFlag() {
        play(resource: "flag", ext: "wav", then: nil)
    }

    func stop() {
        generation += 1
        correctGeneration += 1
        player?.stop()
        player = nil
        correctPlayer?.stop()
        correctPlayer = nil
        clickPlayer?.stop()
        clickPlayer = nil
        movePlayer?.stop()
        movePlayer = nil
        chestPlayer?.stop()
        chestPlayer = nil
        streakPlayer?.stop()
        streakPlayer = nil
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
