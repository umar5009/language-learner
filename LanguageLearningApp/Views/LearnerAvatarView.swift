import SwiftUI

enum AvatarLook {
    static let skins: [Color] = [
        Color(red: 0.36, green: 0.22, blue: 0.16),
        Color(red: 0.55, green: 0.34, blue: 0.22),
        Color(red: 0.76, green: 0.52, blue: 0.34),
        Color(red: 0.90, green: 0.68, blue: 0.50),
        Color(red: 0.98, green: 0.84, blue: 0.72)
    ]

    static let outfits: [Color] = [
        Color(red: 0.18, green: 0.55, blue: 0.72),
        Color(red: 0.86, green: 0.32, blue: 0.38),
        Color(red: 0.28, green: 0.62, blue: 0.38),
        Color(red: 0.93, green: 0.62, blue: 0.18),
        Color(red: 0.42, green: 0.32, blue: 0.72)
    ]

    static func skin(_ index: Int) -> Color {
        skins[min(max(index, 0), skins.count - 1)]
    }

    static func outfit(_ index: Int) -> Color {
        outfits[min(max(index, 0), outfits.count - 1)]
    }
}

struct LearnerAvatarView: View {
    var skinIndex: Int
    var outfitIndex: Int
    var size: CGFloat = 72

    var body: some View {
        let skin = AvatarLook.skin(skinIndex)
        let outfit = AvatarLook.outfit(outfitIndex)
        ZStack {
            Capsule()
                .fill(outfit.opacity(0.95))
                .frame(width: size * 0.46, height: size * 0.42)
                .offset(y: size * 0.22)
            Circle()
                .fill(skin)
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(x: -size * 0.28, y: size * 0.16)
            Circle()
                .fill(skin)
                .frame(width: size * 0.16, height: size * 0.16)
                .offset(x: size * 0.28, y: size * 0.16)
            Circle()
                .fill(skin)
                .frame(width: size * 0.52, height: size * 0.52)
                .offset(y: -size * 0.12)
            Capsule()
                .fill(Color(red: 0.18, green: 0.12, blue: 0.10))
                .frame(width: size * 0.50, height: size * 0.22)
                .offset(y: -size * 0.28)
            Circle()
                .fill(Color.white)
                .frame(width: size * 0.09, height: size * 0.09)
                .offset(x: -size * 0.10, y: -size * 0.12)
            Circle()
                .fill(Color.white)
                .frame(width: size * 0.09, height: size * 0.09)
                .offset(x: size * 0.10, y: -size * 0.12)
            Circle()
                .fill(Color.black.opacity(0.8))
                .frame(width: size * 0.045, height: size * 0.045)
                .offset(x: -size * 0.10, y: -size * 0.11)
            Circle()
                .fill(Color.black.opacity(0.8))
                .frame(width: size * 0.045, height: size * 0.045)
                .offset(x: size * 0.10, y: -size * 0.11)
            Capsule()
                .fill(Color(red: 0.72, green: 0.32, blue: 0.34))
                .frame(width: size * 0.14, height: size * 0.05)
                .offset(y: size * 0.02)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.25), radius: 4, y: 3)
    }
}

struct AvatarPickerView: View {
    @EnvironmentObject var profile: UserProfileStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                GameTheme.bg.ignoresSafeArea()
                VStack(spacing: 22) {
                    LearnerAvatarView(
                        skinIndex: profile.avatarSkinIndex,
                        outfitIndex: profile.avatarOutfitIndex,
                        size: 140
                    )
                    .padding(.top, 12)

                    pickerRow(title: "Skin tone", count: AvatarLook.skins.count, selected: profile.avatarSkinIndex) { index in
                        profile.avatarSkinIndex = index
                    } swatch: { index in
                        AvatarLook.skin(index)
                    }

                    pickerRow(title: "Clothes", count: AvatarLook.outfits.count, selected: profile.avatarOutfitIndex) { index in
                        profile.avatarOutfitIndex = index
                    } swatch: { index in
                        AvatarLook.outfit(index)
                    }

                    Spacer()
                }
                .padding(20)
            }
            .navigationTitle("Your look")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func pickerRow(title: String, count: Int, selected: Int, choose: @escaping (Int) -> Void, swatch: @escaping (Int) -> Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(GameTheme.text)
            HStack(spacing: 12) {
                ForEach(0..<count, id: \.self) { index in
                    Button {
                        choose(index)
                    } label: {
                        Circle()
                            .fill(swatch(index))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Circle()
                                    .stroke(selected == index ? Color.white : Color.clear, lineWidth: 3)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(GameTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
