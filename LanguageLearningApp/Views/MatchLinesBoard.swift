import SwiftUI

struct MatchLinesBoard: View {
    let pairs: [MatchPair]
    @Binding var rightItems: [String]
    let courseName: String
    let englishLabel: String
    let checked: Bool
    @Binding var connections: [String: String]

    @State private var selectedRight: String?
    @State private var draggingRight: String?
    @State private var dragOffset: CGFloat = 0
    @State private var rowFrames: [Int: CGRect] = [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(courseName)
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.muted)
                Spacer()
                Text(englishLabel)
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.muted)
            }

            VStack(spacing: 12) {
                ForEach(Array(pairs.enumerated()), id: \.element.id) { index, pair in
                    HStack(spacing: 14) {
                        matchBox(
                            text: pair.left,
                            aligned: isAligned(index),
                            selected: false,
                            movable: false
                        )

                        if rightItems.indices.contains(index) {
                            let right = rightItems[index]
                            matchBox(
                                text: right,
                                aligned: isAligned(index),
                                selected: selectedRight == right || draggingRight == right,
                                movable: true
                            )
                            .offset(y: draggingRight == right ? dragOffset : 0)
                            .zIndex(draggingRight == right ? 1 : 0)
                            .gesture(reorderGesture(for: right, at: index))
                            .onTapGesture {
                                swapSelection(with: right)
                            }
                        }
                    }
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(key: MatchRowFrameKey.self, value: [index: geo.frame(in: .named("matchBoard"))])
                        }
                    )
                }
            }
            .coordinateSpace(name: "matchBoard")
            .onPreferenceChange(MatchRowFrameKey.self) { rowFrames = $0 }
            .animation(.spring(response: 0.36, dampingFraction: 0.82), value: rightItems)
            .animation(.easeInOut(duration: 0.2), value: selectedRight)
        }
        .onAppear { syncConnections() }
        .onChange(of: rightItems) { _, _ in
            syncConnections()
        }
    }

    private func matchBox(text: String, aligned: Bool, selected: Bool, movable: Bool) -> some View {
        let border: Color = {
            if checked && !aligned { return GameTheme.heart }
            if aligned { return GameTheme.path }
            if selected { return GameTheme.gem }
            return Color.white.opacity(0.16)
        }()
        let fill: Color = {
            if checked && !aligned { return GameTheme.heart.opacity(0.18) }
            if aligned { return GameTheme.path.opacity(0.18) }
            if selected { return Color.white.opacity(0.10) }
            return Color(red: 0.16, green: 0.19, blue: 0.24)
        }()

        return Text(text)
            .font(.subheadline.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(border, lineWidth: aligned || (checked && !aligned) ? 2.5 : 2)
            )
            .overlay(alignment: .topTrailing) {
                if movable && !checked {
                    Image(systemName: "line.3.horizontal")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(8)
                }
            }
            .accessibilityAddTraits(movable ? .isButton : [])
            .accessibilityHint(movable ? "Move this word beside its match" : "Fixed word")
    }

    private func isAligned(_ index: Int) -> Bool {
        guard pairs.indices.contains(index), rightItems.indices.contains(index) else { return false }
        return rightItems[index] == pairs[index].right
    }

    private func reorderGesture(for right: String, at index: Int) -> some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .named("matchBoard"))
            .onChanged { value in
                guard !checked else { return }
                draggingRight = right
                selectedRight = right
                dragOffset = value.translation.height
            }
            .onEnded { value in
                defer {
                    draggingRight = nil
                    dragOffset = 0
                }
                guard !checked else { return }
                let target = rowIndex(at: value.location) ?? index
                moveRight(from: index, to: target)
            }
    }

    private func swapSelection(with right: String) {
        guard !checked else { return }
        if let selectedRight, selectedRight != right,
           let from = rightItems.firstIndex(of: selectedRight),
           let to = rightItems.firstIndex(of: right) {
            moveRight(from: from, to: to)
            self.selectedRight = nil
        } else if selectedRight == right {
            selectedRight = nil
        } else {
            selectedRight = right
        }
    }

    private func moveRight(from: Int, to: Int) {
        guard rightItems.indices.contains(from), rightItems.indices.contains(to), from != to else { return }
        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
            let item = rightItems.remove(at: from)
            rightItems.insert(item, at: to)
        }
        selectedRight = nil
    }

    private func rowIndex(at point: CGPoint) -> Int? {
        rowFrames.min { lhs, rhs in
            abs(lhs.value.midY - point.y) < abs(rhs.value.midY - point.y)
        }?.key
    }

    private func syncConnections() {
        var next: [String: String] = [:]
        for (index, pair) in pairs.enumerated() where rightItems.indices.contains(index) {
            next[pair.left] = rightItems[index]
        }
        connections = next
    }
}

private struct MatchRowFrameKey: PreferenceKey {
    static var defaultValue: [Int: CGRect] = [:]
    static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}
