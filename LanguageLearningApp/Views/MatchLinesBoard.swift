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
    @State private var dragStartIndex: Int?

    private let rowHeight: CGFloat = 52
    private let rowSpacing: CGFloat = 12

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

            HStack(alignment: .top, spacing: 14) {
                VStack(spacing: rowSpacing) {
                    ForEach(Array(pairs.enumerated()), id: \.element.id) { index, pair in
                        matchBox(
                            text: pair.left,
                            aligned: isAligned(index),
                            selected: false,
                            movable: false
                        )
                    }
                }

                ZStack(alignment: .top) {
                    ForEach(rightItems, id: \.self) { right in
                        let index = rightItems.firstIndex(of: right) ?? 0
                        matchBox(
                            text: right,
                            aligned: isAligned(index),
                            selected: selectedRight == right || draggingRight == right,
                            movable: true
                        )
                        .frame(maxWidth: .infinity)
                        .offset(y: blockOffset(for: right))
                        .zIndex(draggingRight == right ? 1 : 0)
                        .transaction { transaction in
                            if draggingRight == right {
                                transaction.animation = nil
                            }
                        }
                        .gesture(reorderGesture(for: right))
                        .onTapGesture {
                            swapSelection(with: right)
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: boardHeight, alignment: .top)
            }
            .coordinateSpace(name: "matchBoard")
            .animation(.spring(response: 0.42, dampingFraction: 0.84), value: rightItems)
            .animation(.spring(response: 0.36, dampingFraction: 0.86), value: selectedRight)
        }
        .onAppear { syncConnections() }
        .onChange(of: rightItems) { _, _ in
            syncConnections()
        }
        .onChange(of: checked) { _, _ in
            settleDrag()
            selectedRight = nil
        }
    }

    private var boardHeight: CGFloat {
        guard !rightItems.isEmpty else { return rowHeight }
        return CGFloat(rightItems.count) * rowHeight + CGFloat(rightItems.count - 1) * rowSpacing
    }

    private func blockOffset(for right: String) -> CGFloat {
        let index = rightItems.firstIndex(of: right) ?? 0
        let slot = CGFloat(index) * rowPitch
        if draggingRight == right {
            return slot + dragOffset
        }
        return slot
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
            .frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: rowHeight)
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
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityAddTraits(movable ? .isButton : [])
            .accessibilityHint(movable ? "Move this word beside its match" : "Fixed word")
    }

    private func isAligned(_ index: Int) -> Bool {
        guard pairs.indices.contains(index), rightItems.indices.contains(index) else { return false }
        return rightItems[index] == pairs[index].right
    }

    private func reorderGesture(for right: String) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .named("matchBoard"))
            .onChanged { value in
                guard !checked else { return }
                if dragStartIndex == nil {
                    dragStartIndex = rightItems.firstIndex(of: right)
                }
                draggingRight = right
                selectedRight = right

                guard let current = rightItems.firstIndex(of: right) else { return }
                let target = rowIndex(at: value.location) ?? current
                if target != current {
                    moveRight(from: current, to: target, playSound: true)
                }

                let settled = rightItems.firstIndex(of: right) ?? current
                let start = dragStartIndex ?? settled
                dragOffset = value.translation.height - CGFloat(settled - start) * rowPitch
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                    settleDrag()
                }
            }
    }

    private func swapSelection(with right: String) {
        guard !checked else { return }
        if let selectedRight, selectedRight != right,
           let from = rightItems.firstIndex(of: selectedRight),
           let to = rightItems.firstIndex(of: right) {
            moveRight(from: from, to: to, playSound: true)
            withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
                self.selectedRight = nil
            }
        } else if selectedRight == right {
            selectedRight = nil
        } else {
            selectedRight = right
        }
    }

    private func moveRight(from: Int, to: Int, playSound: Bool) {
        guard rightItems.indices.contains(from), rightItems.indices.contains(to), from != to else { return }
        withAnimation(.spring(response: 0.40, dampingFraction: 0.82)) {
            let item = rightItems.remove(at: from)
            rightItems.insert(item, at: to)
        }
        if playSound {
            AnswerSoundPlayer.shared.playSelectClick()
        }
    }

    private func settleDrag() {
        draggingRight = nil
        dragOffset = 0
        dragStartIndex = nil
    }

    private var rowPitch: CGFloat {
        rowHeight + rowSpacing
    }

    private func rowIndex(at point: CGPoint) -> Int? {
        guard !rightItems.isEmpty else { return nil }
        let raw = Int((point.y / rowPitch).rounded(.down))
        return min(max(raw, 0), rightItems.count - 1)
    }

    private func syncConnections() {
        var next: [String: String] = [:]
        for (index, pair) in pairs.enumerated() where rightItems.indices.contains(index) {
            next[pair.left] = rightItems[index]
        }
        connections = next
    }
}
