import ImageIO
import SwiftUI
import UIKit

struct AnimatedGIFView: UIViewRepresentable {
    let resource: String
    var ext: String = "gif"
    var playOnce: Bool = true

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
        view.load(resource: resource, ext: ext, playOnce: playOnce)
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
    private var frameDuration: CFTimeInterval = 0.04
    private var elapsed: CFTimeInterval = 0
    private var displayLink: CADisplayLink?

    func load(resource: String, ext: String, playOnce: Bool) {
        stop()
        self.playOnce = playOnce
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

struct JewelBoxOpenOverlay: View {
    let rewardText: String
    var onFinished: () -> Void

    var body: some View {
        ZStack {
            Color(red: 0.12, green: 0.09, blue: 0.24)
                .ignoresSafeArea()
            AnimatedGIFView(resource: "chest_gem_reward")
                .padding(.horizontal, 12)
                .padding(.vertical, 36)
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
                .padding(.bottom, 36)
            }
        }
        .onAppear {
            AnswerSoundPlayer.shared.playChestOpen()
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
                onFinished()
            }
        }
        .accessibilityLabel(rewardText)
    }
}
