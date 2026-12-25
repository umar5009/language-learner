import SwiftUI

enum GameTheme {
    static let bg = Color(red: 0.07, green: 0.10, blue: 0.16)
    static let bgElevated = Color(red: 0.11, green: 0.15, blue: 0.22)
    static let card = Color(red: 0.14, green: 0.18, blue: 0.27)
    static let stroke = Color.white.opacity(0.08)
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
                .foregroundStyle(GameTheme.text)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(GameTheme.card)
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
                .background(enabled ? fill : GameTheme.locked)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: enabled ? fill.opacity(0.35) : .clear, radius: 0, y: 4)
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
                .background(enabled ? fill : Color(red: 0.22, green: 0.25, blue: 0.30))
                .foregroundStyle(enabled ? Color(red: 0.08, green: 0.16, blue: 0.10) : Color.white.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: enabled ? fill.opacity(0.45) : .clear, radius: 0, y: 4)
        }
        .disabled(!enabled)
    }
}
