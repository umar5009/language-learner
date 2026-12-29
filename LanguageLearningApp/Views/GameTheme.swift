import SwiftUI

enum GameTheme {
    static let canvasTop = Color(red: 0.973, green: 0.780, blue: 0.298)
    static let canvasBottom = Color(red: 0.122, green: 0.624, blue: 0.675)
    static let ink = Color(red: 0.10, green: 0.22, blue: 0.24)
    static let bg = Color(red: 0.07, green: 0.10, blue: 0.16)
    static let bgElevated = Color(red: 0.11, green: 0.15, blue: 0.22)
    static let card = Color.white.opacity(0.42)
    static let stroke = Color.white.opacity(0.55)
    static let path = Color(red: 0.28, green: 0.78, blue: 0.42)
    static let pathDark = Color(red: 0.16, green: 0.52, blue: 0.28)
    static let gold = Color(red: 0.98, green: 0.76, blue: 0.22)
    static let heart = Color(red: 0.95, green: 0.32, blue: 0.42)
    static let gem = Color(red: 0.86, green: 0.18, blue: 0.40)
    static let locked = Color(red: 0.28, green: 0.33, blue: 0.42)
    static let text = Color.white
    static let muted = Color.white.opacity(0.62)

    static func display(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func title(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func body(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func button(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static var canvasGradient: LinearGradient {
        LinearGradient(
            colors: [canvasTop, Color(red: 0.55, green: 0.82, blue: 0.58), canvasBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

struct OwlCanvasBackground: View {
    var body: some View {
        GameTheme.canvasGradient
            .ignoresSafeArea()
    }
}

struct OwlGlassFill: View {
    var radius: CGFloat = 18

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.white.opacity(0.28))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(0.62), lineWidth: 1)
            )
    }
}

struct OwlGlassSheet: View {
    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(Color.white.opacity(0.22))
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color.white.opacity(0.45))
                    .frame(height: 1)
            }
    }
}

struct OwlGlassButtonFill: View {
    var radius: CGFloat = 16
    var enabled: Bool = true

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Color.white.opacity(enabled ? 0.36 : 0.16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Color.white.opacity(enabled ? 0.72 : 0.35), lineWidth: 1)
            )
    }
}

struct OwlGlassRowFill: View {
    var body: some View {
        OwlGlassFill(radius: 16)
            .padding(.vertical, 3)
            .padding(.horizontal, 2)
    }
}

extension View {
    func owlGlassCard(radius: CGFloat = 18) -> some View {
        background { OwlGlassFill(radius: radius) }
    }

    func owlGlassButton(radius: CGFloat = 16, enabled: Bool = true) -> some View {
        background { OwlGlassButtonFill(radius: radius, enabled: enabled) }
    }
}

struct GameStatChip: View {
    var icon: String? = nil
    var image: String? = nil
    let value: String
    let tint: Color

    var body: some View {
        HStack(spacing: 5) {
            if let image {
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
            } else if let icon {
                Image(systemName: icon)
                    .foregroundStyle(tint)
            }
            Text(value)
                .font(.subheadline.bold().monospacedDigit())
                .foregroundStyle(GameTheme.ink)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial)
        .background(Color.white.opacity(0.28))
        .clipShape(Capsule())
    }
}

struct GamePrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var fill: Color = GameTheme.path
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(GameTheme.button())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .owlGlassButton(radius: 16, enabled: enabled)
                .foregroundStyle(enabled ? GameTheme.ink : GameTheme.ink.opacity(0.4))
        }
        .disabled(!enabled)
    }
}

struct PuzzleCheckButton: View {
    let title: String
    var enabled: Bool
    var fill: Color = GameTheme.path
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(GameTheme.button())
                .tracking(0.2)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .owlGlassButton(radius: 16, enabled: enabled)
                .foregroundStyle(enabled ? GameTheme.ink : GameTheme.ink.opacity(0.35))
        }
        .disabled(!enabled)
    }
}

struct OwlGlassButtonStyle: ButtonStyle {
    var radius: CGFloat = 14
    var expands: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.bold())
            .foregroundStyle(GameTheme.ink)
            .frame(maxWidth: expands ? .infinity : nil)
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .owlGlassButton(radius: radius)
            .opacity(configuration.isPressed ? 0.86 : 1)
    }
}
