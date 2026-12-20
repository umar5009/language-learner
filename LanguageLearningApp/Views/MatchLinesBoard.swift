import SwiftUI

struct MatchLinesBoard: View {
    let pairs: [MatchPair]
    let rightItems: [String]
    let courseName: String
    let englishLabel: String
    let checked: Bool
    @Binding var connections: [String: String]

    @State private var anchors: [String: CGPoint] = [:]
    @State private var dragStart: CGPoint?
    @State private var dragCurrent: CGPoint?
    @State private var activeLeft: String?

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

            ZStack(alignment: .top) {
                HStack(alignment: .top, spacing: 56) {
                    VStack(spacing: 12) {
                        ForEach(pairs) { pair in
                            matchBox(
                                text: pair.left,
                                key: "L:\(pair.left)",
                                selected: activeLeft == pair.left || connections[pair.left] != nil,
                                correct: checked ? connections[pair.left] == pair.right : nil
                            )
                            .gesture(drawGesture(fromLeft: pair.left))
                        }
                    }
                    VStack(spacing: 12) {
                        ForEach(rightItems, id: \.self) { right in
                            matchBox(
                                text: right,
                                key: "R:\(right)",
                                selected: connections.values.contains(right),
                                correct: checked ? isRightCorrect(right) : nil
                            )
                        }
                    }
                }

                Canvas { context, _ in
                    for (left, right) in connections {
                        guard let start = anchors["L:\(left)"], let end = anchors["R:\(right)"] else { continue }
                        var path = Path()
                        path.move(to: start)
                        path.addLine(to: end)
                        let ok = pairs.contains { $0.left == left && $0.right == right }
                        let color: Color = checked ? (ok ? GameTheme.path : GameTheme.heart) : GameTheme.gem
                        context.stroke(path, with: .color(color), lineWidth: 3)
                    }
                    if let dragStart, let dragCurrent {
                        var path = Path()
                        path.move(to: dragStart)
                        path.addLine(to: dragCurrent)
                        context.stroke(path, with: .color(GameTheme.gold), style: StrokeStyle(lineWidth: 3, dash: [6, 4]))
                    }
                }
                .allowsHitTesting(false)
            }
            .coordinateSpace(name: "matchBoard")
            .fixedSize(horizontal: false, vertical: true)
            .onPreferenceChange(MatchAnchorKey.self) { anchors = $0 }
        }
    }

    private func matchBox(text: String, key: String, selected: Bool, correct: Bool?) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(boxFill(selected: selected, correct: correct))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(selected ? GameTheme.gem : Color.white.opacity(0.16), lineWidth: 2)
            )
            .background(
                GeometryReader { geo in
                    Color.clear.preference(
                        key: MatchAnchorKey.self,
                        value: [key: CGPoint(x: geo.frame(in: .named("matchBoard")).midX, y: geo.frame(in: .named("matchBoard")).midY)]
                    )
                }
            )
    }

    private func boxFill(selected: Bool, correct: Bool?) -> Color {
        if let correct {
            return correct ? GameTheme.path.opacity(0.28) : GameTheme.heart.opacity(0.28)
        }
        return selected ? Color.white.opacity(0.10) : Color(red: 0.16, green: 0.19, blue: 0.24)
    }

    private func drawGesture(fromLeft left: String) -> some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .named("matchBoard"))
            .onChanged { value in
                guard !checked else { return }
                activeLeft = left
                dragStart = anchors["L:\(left)"] ?? value.startLocation
                dragCurrent = value.location
            }
            .onEnded { value in
                defer {
                    dragStart = nil
                    dragCurrent = nil
                    activeLeft = nil
                }
                guard !checked else { return }
                if let right = rightItem(at: value.location) {
                    connections = connections.filter { $0.value != right }
                    connections[left] = right
                }
            }
    }

    private func rightItem(at point: CGPoint) -> String? {
        rightItems.first { right in
            guard let center = anchors["R:\(right)"] else { return false }
            return abs(center.y - point.y) < 30 && point.x > center.x - 90
        }
    }

    private func isRightCorrect(_ right: String) -> Bool {
        guard let left = connections.first(where: { $0.value == right })?.key else { return false }
        return pairs.contains { $0.left == left && $0.right == right }
    }
}

private struct MatchAnchorKey: PreferenceKey {
    static var defaultValue: [String: CGPoint] = [:]
    static func reduce(value: inout [String: CGPoint], nextValue: () -> [String: CGPoint]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}
