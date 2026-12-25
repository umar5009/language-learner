import AVFoundation
import ImageIO
import SwiftUI
import UIKit

struct AnimatedGIFView: UIViewRepresentable {
    let resource: String
    var ext: String = "gif"
    var playOnce: Bool = true
    var holdFrame: Int? = nil

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear
        let view = GIFImageView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFit
        view.backgroundColor = .clear
        view.clipsToBounds = true
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .vertical)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        container.addSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            view.topAnchor.constraint(equalTo: container.topAnchor),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        view.load(resource: resource, ext: ext, playOnce: playOnce, holdFrame: holdFrame)
        context.coordinator.imageView = view
        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.imageView?.stop()
    }

    final class Coordinator {
        var imageView: GIFImageView?
    }
}

final class GIFImageView: UIImageView {
    private var source: CGImageSource?
    private var frameCount = 0
    private var frameIndex = 0
    private var playOnce = true
    private var holdFrame: Int?
    private var frameDuration: CFTimeInterval = 0.04
    private var elapsed: CFTimeInterval = 0
    private var displayLink: CADisplayLink?

    func load(resource: String, ext: String, playOnce: Bool, holdFrame: Int? = nil) {
        stop()
        self.playOnce = playOnce
        self.holdFrame = holdFrame
        guard let url = Bundle.main.url(forResource: resource, withExtension: ext)
                ?? Bundle.main.url(forResource: resource, withExtension: ext, subdirectory: "Resources"),
              let data = try? Data(contentsOf: url),
              let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return
        }
        self.source = source
        frameCount = CGImageSourceGetCount(source)
        frameIndex = 0
        elapsed = 0
        frameDuration = duration(of: 0)
        show(frame: 0)
        guard frameCount > 1 else { return }
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func tick(_ link: CADisplayLink) {
        elapsed += link.duration
        guard elapsed >= frameDuration else { return }
        elapsed = 0
        let next = frameIndex + 1
        if next >= frameCount {
            if playOnce {
                if let holdFrame, holdFrame < frameCount {
                    frameIndex = holdFrame
                    show(frame: holdFrame)
                }
                stop()
                return
            }
            frameIndex = 0
        } else {
            frameIndex = next
        }
        frameDuration = duration(of: frameIndex)
        show(frame: frameIndex)
    }

    private func show(frame index: Int) {
        guard let source, let image = CGImageSourceCreateImageAtIndex(source, index, nil) else { return }
        self.image = UIImage(cgImage: image)
    }

    private func duration(of index: Int) -> CFTimeInterval {
        guard let source,
              let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
              let gif = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any] else {
            return 0.04
        }
        let unclamped = gif[kCGImagePropertyGIFUnclampedDelayTime] as? Double
        let clamped = gif[kCGImagePropertyGIFDelayTime] as? Double
        let value = unclamped ?? clamped ?? 0.04
        return value < 0.02 ? 0.04 : value
    }
}

struct ChestVideoView: UIViewRepresentable {
    let resource: String
    var onFinished: () -> Void

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.backgroundColor = .clear
        context.coordinator.onFinished = onFinished
        view.play(resource: resource, coordinator: context.coordinator)
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        context.coordinator.onFinished = onFinished
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    static func dismantleUIView(_ uiView: PlayerContainerView, coordinator: Coordinator) {
        if let endObserver = coordinator.endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            coordinator.endObserver = nil
        }
        uiView.stop()
    }

    final class Coordinator {
        var onFinished: () -> Void = {}
        var endObserver: NSObjectProtocol?
    }
}

final class PlayerContainerView: UIView {
    private var player: AVPlayer?
    private let playerLayer = AVPlayerLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        playerLayer.videoGravity = .resizeAspect
        layer.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer.frame = bounds
    }

    func play(resource: String, coordinator: ChestVideoView.Coordinator) {
        stop()
        guard let url = Bundle.main.url(forResource: resource, withExtension: "mp4")
                ?? Bundle.main.url(forResource: resource, withExtension: "mp4", subdirectory: "Resources") else {
            coordinator.onFinished()
            return
        }
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.actionAtItemEnd = .pause
        self.player = player
        playerLayer.player = player
        coordinator.endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            coordinator.onFinished()
        }
        player.play()
    }

    func stop() {
        player?.pause()
        player = nil
        playerLayer.player = nil
    }
}

struct JewelBoxOpenOverlay: View {
    let rewardText: String
    var autoDismiss: Bool = true
    var playsCompanionVideo: Bool = false
    var onFinished: () -> Void

    @State private var showingCompanionGIF = false

    var body: some View {
        ZStack {
            Color(red: 0.12, green: 0.09, blue: 0.24)
                .ignoresSafeArea()
            Group {
                if playsCompanionVideo && !showingCompanionGIF {
                    ChestVideoView(resource: "chest_open_gold") {
                        showingCompanionGIF = true
                        AnswerSoundPlayer.shared.playChestOpen()
                    }
                } else {
                    AnimatedGIFView(resource: "chest_gem_reward", holdFrame: 78)
                }
            }
            .padding(.horizontal, 4)
            .padding(.top, 12)
            .padding(.bottom, autoDismiss ? 72 : 120)
            VStack {
                Spacer()
                HStack(spacing: 8) {
                    Image("GemIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                    Text(rewardText)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Color.black.opacity(0.28))
                .clipShape(Capsule())
                .padding(.bottom, autoDismiss ? 36 : 18)

                if !autoDismiss {
                    Button(action: onFinished) {
                        HStack {
                            Text("CONTINUE")
                                .font(.headline.weight(.heavy))
                            Spacer()
                            Image(systemName: "arrow.right")
                                .font(.headline.bold())
                                .padding(8)
                                .background(Circle().fill(Color.white.opacity(0.22)))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.22, green: 0.68, blue: 0.42))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 22)
                    .padding(.bottom, 18)
                }
            }
        }
        .onAppear {
            if playsCompanionVideo {
                try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])
                try? AVAudioSession.sharedInstance().setActive(true)
            } else {
                AnswerSoundPlayer.shared.playChestOpen()
            }
            guard autoDismiss else { return }
            let delay = playsCompanionVideo ? 10.6 : 4.5
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                onFinished()
            }
        }
        .accessibilityLabel(rewardText)
    }
}
