import SwiftUI

struct CityModuleView: View {
    let course: LanguageCourse
    let unit: LessonUnit
    let cityName: String
    let onClose: () -> Void

    @EnvironmentObject var gameStore: GameStore

    @State private var activeNode: LessonNode?
    @State private var showLivesAlert = false
    @State private var pulse = false
    @State private var moduleComplete = false

    private var orderedIds: [String] { unit.nodes.map(\.id) }
    private var completedCount: Int {
        gameStore.completedCount(courseId: course.id, nodeIds: orderedIds)
    }
    private var cleared: Bool {
        gameStore.isUnitCleared(courseId: course.id, nodeIds: orderedIds)
    }
    private var currentId: String? {
        orderedIds.first { !gameStore.isLessonCompleted(courseId: course.id, nodeId: $0) }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                cityBackdrop
                VStack(spacing: 0) {
                    header
                    Spacer(minLength: 8)
                    cityRing(in: geo.size)
                    Spacer(minLength: 8)
                    footer
                }
                if moduleComplete {
                    moduleCompleteCard
                }
            }
        }
        .preferredColorScheme(.light)
        .fullScreenCover(item: $activeNode, onDismiss: {
            if cleared {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                    moduleComplete = true
                }
            }
        }) { node in
            if let week = LessonPathBuilder.week(for: node, in: course) {
                LessonSessionView(course: course, week: week, node: node)
            }
        }
        .alert("Not enough gems", isPresented: $showLivesAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Come back when you have more gems, or keep practising.")
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
            if cleared {
                moduleComplete = true
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Button(action: onClose) {
                Image(systemName: "chevron.left")
                    .font(.headline.bold())
                    .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.24))
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.92))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 2) {
                Text("Module \(unit.index) · \(CourseStartCatalog.cefrLabel(for: unit.index))")
                    .font(.caption.bold())
                    .foregroundStyle(Color(red: 0.18, green: 0.48, blue: 0.46))
                Text(cityName)
                    .font(.title2.bold())
                    .foregroundStyle(Color(red: 0.10, green: 0.20, blue: 0.22))
                Text(unit.title)
                    .font(.subheadline)
                    .foregroundStyle(Color(red: 0.28, green: 0.36, blue: 0.38))
            }
            Spacer()
            VStack(spacing: 2) {
                Text("\(completedCount)/\(unit.nodes.count)")
                    .font(.headline.bold())
                Text("POINTS")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private func cityRing(in size: CGSize) -> some View {
        let side = min(size.width - 24, size.height * 0.62)
        return ZStack {
            citySketch
                .frame(width: side * 0.46, height: side * 0.46)
            Circle()
                .stroke(Color(red: 0.99, green: 0.84, blue: 0.32), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .frame(width: side * 0.72, height: side * 0.72)
            Circle()
                .trim(from: 0, to: CGFloat(completedCount) / CGFloat(max(unit.nodes.count, 1)))
                .stroke(Color(red: 0.18, green: 0.68, blue: 0.36), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: side * 0.72, height: side * 0.72)
            ForEach(Array(unit.nodes.enumerated()), id: \.element.id) { index, node in
                pointView(node, index: index, count: unit.nodes.count, side: side)
            }
        }
        .frame(width: side, height: side)
    }

    private func pointView(_ node: LessonNode, index: Int, count: Int, side: CGFloat) -> some View {
        let completed = gameStore.isLessonCompleted(courseId: course.id, nodeId: node.id)
        let unlocked = gameStore.isNodeUnlocked(courseId: course.id, nodeId: node.id, orderedIds: orderedIds)
        let current = node.id == currentId
        let angle = -CGFloat.pi / 2 + (2 * CGFloat.pi) * CGFloat(index) / CGFloat(max(count, 1))
        let radius = side * 0.36
        return Button {
            guard unlocked else { return }
            if !completed && !gameStore.canAffordQuestion {
                showLivesAlert = true
                return
            }
            activeNode = node
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if current {
                        Circle()
                            .stroke(Color.orange.opacity(0.45), lineWidth: 3)
                            .frame(width: 62, height: 62)
                            .scaleEffect(pulse ? 1.12 : 0.94)
                    }
                    Circle()
                        .fill(Color.white)
                        .frame(width: current ? 52 : 44, height: current ? 52 : 44)
                    Circle()
                        .fill(pointFill(completed: completed, current: current, unlocked: unlocked, test: node.kind == .checkpoint))
                        .frame(width: current ? 44 : 36, height: current ? 44 : 36)
                    Image(systemName: pointIcon(node: node, completed: completed, unlocked: unlocked))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text(node.title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(red: 0.12, green: 0.22, blue: 0.24))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.92))
                    .clipShape(Capsule())
            }
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
        .offset(x: cos(angle) * radius, y: sin(angle) * radius)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Text(cleared ? "City complete. The next module is open." : "Finish every point, then take the module test.")
                .font(.subheadline)
                .foregroundStyle(Color(red: 0.18, green: 0.28, blue: 0.30))
                .multilineTextAlignment(.center)
            if let current = unit.nodes.first(where: { $0.id == currentId }) {
                Button {
                    if !gameStore.canAffordQuestion {
                        showLivesAlert = true
                        return
                    }
                    activeNode = current
                } label: {
                    Text(current.kind == .checkpoint ? "Start module test" : "Start \(current.title)")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.18, green: 0.62, blue: 0.48))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
            }
        }
        .padding(.bottom, 22)
    }

    private var moduleCompleteCard: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 42))
                .foregroundStyle(Color(red: 0.18, green: 0.68, blue: 0.36))
            Text("Module \(unit.index) complete")
                .font(.title2.bold())
            Text("\(cityName) is finished. Continue to the next city.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button(action: onClose) {
                Text("Back to the map")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(red: 0.18, green: 0.62, blue: 0.48))
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(22)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.16), radius: 16, y: 6)
        .padding(.horizontal, 28)
    }

    private var cityBackdrop: some View {
        LinearGradient(
            colors: [
                Color(red: 0.62, green: 0.82, blue: 0.90),
                Color(red: 0.78, green: 0.90, blue: 0.78),
                Color(red: 0.93, green: 0.90, blue: 0.74)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    private var citySketch: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.42, green: 0.62, blue: 0.48).opacity(0.28))
            HStack(alignment: .bottom, spacing: 6) {
                building(width: 22, height: 46, color: Color(red: 0.86, green: 0.52, blue: 0.32))
                building(width: 28, height: 68, color: Color(red: 0.32, green: 0.52, blue: 0.62))
                building(width: 20, height: 38, color: Color(red: 0.78, green: 0.42, blue: 0.38))
                building(width: 26, height: 58, color: Color(red: 0.28, green: 0.46, blue: 0.52))
            }
            .padding(.bottom, 10)
        }
    }

    private func building(width: CGFloat, height: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(color)
            .frame(width: width, height: height)
            .overlay(alignment: .top) {
                VStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { _ in
                        HStack(spacing: 3) {
                            Capsule().fill(Color.white.opacity(0.55)).frame(width: 5, height: 6)
                            Capsule().fill(Color.white.opacity(0.55)).frame(width: 5, height: 6)
                        }
                    }
                }
                .padding(.top, 8)
            }
    }

    private func pointFill(completed: Bool, current: Bool, unlocked: Bool, test: Bool) -> Color {
        if completed { return Color(red: 0.18, green: 0.68, blue: 0.36) }
        if current { return Color(red: 0.98, green: 0.58, blue: 0.12) }
        if test && unlocked { return Color(red: 0.46, green: 0.32, blue: 0.72) }
        if unlocked { return Color(red: 0.22, green: 0.56, blue: 0.74) }
        return Color(red: 0.42, green: 0.48, blue: 0.52)
    }

    private func pointIcon(node: LessonNode, completed: Bool, unlocked: Bool) -> String {
        if completed { return "checkmark" }
        if !unlocked { return "lock.fill" }
        if node.kind == .checkpoint { return "flag.checkered" }
        return node.kind.icon
    }
}
