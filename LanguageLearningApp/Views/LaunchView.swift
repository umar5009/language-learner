import SwiftUI

/// Animated splash after the static launch storyboard. Uses the LinguaPath icon: teal field, speech tile, gem, and letters.
struct LaunchView: View {
    var onFinished: () -> Void

    @EnvironmentObject var profile: UserProfileStore

    @State private var glow = false
    @State private var iconIn = false
    @State private var letters = false
    @State private var wordmark = false
    @State private var underline: CGFloat = 0
    @State private var fadeOut = false

    private let tealTop = Color(red: 0.07, green: 0.24, blue: 0.28)
    private let tealBottom = Color(red: 0.04, green: 0.16, blue: 0.20)
    private let gold = Color(red: 0.93, green: 0.74, blue: 0.32)
    private let lettersOnPath = ["A", "Ñ", "Ö", "É", "Å"]

    var body: some View {
        ZStack {
            LinearGradient(colors: [tealTop, tealBottom], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.18, green: 0.62, blue: 0.52).opacity(0.28))
                .frame(width: 280, height: 280)
                .blur(radius: 30)
                .scaleEffect(glow ? 1.15 : 0.7)
                .opacity(glow ? 0.9 : 0.2)

            VStack(spacing: 26) {
                ZStack {
                    ForEach(Array(lettersOnPath.enumerated()), id: \.offset) { index, letter in
                        letterTile(letter, index: index)
                    }

                    Image("LaunchMark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 168, height: 168)
                        .clipShape(RoundedRectangle(cornerRadius: 38, style: .continuous))
                        .shadow(color: .black.opacity(0.35), radius: 18, y: 12)
                        .scaleEffect(iconIn ? 1 : 0.42)
                        .opacity(iconIn ? 1 : 0)
                        .rotationEffect(.degrees(iconIn ? 0 : -16))
                        .offset(y: iconIn ? 0 : 28)
                }
                .frame(width: 280, height: 250)

                VStack(spacing: 10) {
                    Text(profile.text(.appName))
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Capsule()
                        .fill(gold)
                        .frame(width: 132 * underline, height: 4)
                    Text(profile.text(.launchTagline))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(gold.opacity(0.95))
                        .multilineTextAlignment(.center)
                }
                .opacity(wordmark ? 1 : 0)
                .offset(y: wordmark ? 0 : 18)
            }
        }
        .opacity(fadeOut ? 0 : 1)
        .onAppear { runAnimation() }
        .accessibilityHidden(true)
    }

    private func letterTile(_ letter: String, index: Int) -> some View {
        let spots: [(CGFloat, CGFloat)] = [(-108, -78), (112, -70), (-118, 72), (116, 78), (0, -118)]
        let spot = spots[index]
        return Text(letter)
            .font(.system(size: 20, weight: .bold, design: .rounded))
            .foregroundStyle(Color(red: 0.08, green: 0.22, blue: 0.24))
            .frame(width: 42, height: 42)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(red: 0.96, green: 0.93, blue: 0.84))
            )
            .shadow(color: .black.opacity(0.22), radius: 6, y: 3)
            .offset(x: letters ? spot.0 : 0, y: letters ? spot.1 : 18)
            .scaleEffect(letters ? 1 : 0.2)
            .opacity(letters ? 1 : 0)
            .animation(.spring(response: 0.52, dampingFraction: 0.68).delay(0.28 + Double(index) * 0.07), value: letters)
    }

    private func runAnimation() {
        withAnimation(.easeOut(duration: 0.9)) {
            glow = true
        }
        withAnimation(.spring(response: 0.68, dampingFraction: 0.7)) {
            iconIn = true
        }
        letters = true
        withAnimation(.easeOut(duration: 0.45).delay(0.55)) {
            wordmark = true
        }
        withAnimation(.easeInOut(duration: 0.55).delay(0.75)) {
            underline = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.35) {
            withAnimation(.easeInOut(duration: 0.4)) {
                fadeOut = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                onFinished()
            }
        }
    }
}

#Preview {
    LaunchView(onFinished: {})
        .environmentObject(UserProfileStore.shared)
}
