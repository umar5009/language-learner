import SwiftUI

struct PathMapBackground: View {
    var height: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(
                colors: [
                    Color(red: 0.47, green: 0.78, blue: 0.94),
                    Color(red: 0.62, green: 0.86, blue: 0.70),
                    Color(red: 0.78, green: 0.86, blue: 0.52),
                    Color(red: 0.42, green: 0.70, blue: 0.48),
                    Color(red: 0.33, green: 0.58, blue: 0.46)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            parchmentWash
            river
            lake
            mountains
            hills
            decorations
            compass
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipped()
    }

    private var parchmentWash: some View {
        LinearGradient(
            colors: [
                Color(red: 0.96, green: 0.90, blue: 0.72).opacity(0.18),
                Color.clear,
                Color(red: 0.93, green: 0.84, blue: 0.58).opacity(0.16)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var river: some View {
        Path { path in
            path.move(to: CGPoint(x: 36, y: 0))
            var y: CGFloat = 0
            var left = true
            while y < height {
                let x: CGFloat = left ? 78 : 148
                path.addQuadCurve(to: CGPoint(x: x, y: y + 170), control: CGPoint(x: left ? 18 : 188, y: y + 85))
                y += 170
                left.toggle()
            }
        }
        .stroke(Color(red: 0.28, green: 0.62, blue: 0.88).opacity(0.62), style: StrokeStyle(lineWidth: 26, lineCap: .round))
        .overlay(
            Path { path in
                path.move(to: CGPoint(x: 36, y: 0))
                var y: CGFloat = 0
                var left = true
                while y < height {
                    let x: CGFloat = left ? 78 : 148
                    path.addQuadCurve(to: CGPoint(x: x, y: y + 170), control: CGPoint(x: left ? 18 : 188, y: y + 85))
                    y += 170
                    left.toggle()
                }
            }
            .stroke(Color.white.opacity(0.28), style: StrokeStyle(lineWidth: 8, lineCap: .round))
        )
    }

    private var lake: some View {
        VStack {
            Spacer().frame(height: min(height * 0.18, 220))
            Ellipse()
                .fill(Color(red: 0.32, green: 0.66, blue: 0.90).opacity(0.55))
                .frame(width: 120, height: 54)
                .overlay(
                    Ellipse()
                        .stroke(Color.white.opacity(0.35), lineWidth: 3)
                )
                .padding(.leading, 28)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var mountains: some View {
        VStack(spacing: 0) {
            ForEach(0..<max(Int(height / 280), 1), id: \.self) { index in
                HStack(alignment: .bottom, spacing: -18) {
                    mountain(width: 92, height: 58, color: Color(red: 0.42, green: 0.58, blue: 0.62).opacity(0.55))
                    mountain(width: 120, height: 78, color: Color(red: 0.36, green: 0.52, blue: 0.58).opacity(0.5))
                    Spacer()
                    if index.isMultiple(of: 2) {
                        mountain(width: 110, height: 70, color: Color(red: 0.40, green: 0.56, blue: 0.60).opacity(0.48))
                    }
                }
                .padding(.horizontal, 10)
                .frame(height: 280, alignment: .top)
                .padding(.top, 18)
            }
        }
    }

    private func mountain(width: CGFloat, height: CGFloat, color: Color) -> some View {
        Triangle()
            .fill(color)
            .frame(width: width, height: height)
            .overlay(alignment: .top) {
                Triangle()
                    .fill(Color.white.opacity(0.55))
                    .frame(width: width * 0.28, height: height * 0.28)
                    .padding(.top, 2)
            }
    }

    private var hills: some View {
        VStack(spacing: 0) {
            ForEach(0..<max(Int(height / 200), 1), id: \.self) { index in
                HStack {
                    if index.isMultiple(of: 2) {
                        hill(width: 190, color: Color(red: 0.34, green: 0.62, blue: 0.36).opacity(0.5))
                        Spacer()
                        hill(width: 150, color: Color(red: 0.28, green: 0.56, blue: 0.40).opacity(0.42))
                    } else {
                        hill(width: 140, color: Color(red: 0.30, green: 0.58, blue: 0.38).opacity(0.46))
                        Spacer()
                        hill(width: 200, color: Color(red: 0.36, green: 0.64, blue: 0.34).opacity(0.46))
                    }
                }
                .padding(.horizontal, 8)
                .frame(height: 200, alignment: .bottom)
            }
        }
    }

    private func hill(width: CGFloat, color: Color) -> some View {
        Ellipse()
            .fill(color)
            .frame(width: width, height: 72)
    }

    private var decorations: some View {
        VStack(spacing: 0) {
            ForEach(0..<max(Int(height / 150), 1), id: \.self) { index in
                HStack {
                    if index.isMultiple(of: 3) {
                        treeCluster.padding(.leading, 16)
                        Spacer()
                        cottage.padding(.trailing, 20)
                    } else if index.isMultiple(of: 2) {
                        flowerPatch.padding(.leading, 26)
                        Spacer()
                        treeCluster.padding(.trailing, 14)
                    } else {
                        cottage.padding(.leading, 18)
                        Spacer()
                        flowerPatch.padding(.trailing, 28)
                    }
                }
                .frame(height: 150)
            }
        }
    }

    private var treeCluster: some View {
        HStack(alignment: .bottom, spacing: -8) {
            tree(scale: 0.82)
            tree(scale: 1)
            tree(scale: 0.74)
        }
    }

    private func tree(scale: CGFloat) -> some View {
        VStack(spacing: -6) {
            Circle()
                .fill(Color(red: 0.16, green: 0.50, blue: 0.26))
                .frame(width: 30 * scale, height: 30 * scale)
            Capsule()
                .fill(Color(red: 0.45, green: 0.28, blue: 0.14))
                .frame(width: 6 * scale, height: 14 * scale)
        }
    }

    private var cottage: some View {
        VStack(spacing: 0) {
            Triangle()
                .fill(Color(red: 0.78, green: 0.32, blue: 0.28))
                .frame(width: 42, height: 18)
            RoundedRectangle(cornerRadius: 3)
                .fill(Color(red: 0.96, green: 0.90, blue: 0.74))
                .frame(width: 34, height: 24)
                .overlay(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color(red: 0.45, green: 0.28, blue: 0.16))
                        .frame(width: 8, height: 12)
                }
        }
        .shadow(color: .black.opacity(0.12), radius: 2, y: 2)
    }

    private var flowerPatch: some View {
        HStack(spacing: 4) {
            flower(Color(red: 0.95, green: 0.45, blue: 0.62))
            flower(Color(red: 0.98, green: 0.82, blue: 0.28))
            flower(Color(red: 0.72, green: 0.48, blue: 0.92))
        }
    }

    private func flower(_ color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 10, height: 10)
            .overlay(Circle().fill(Color.white.opacity(0.7)).frame(width: 3, height: 3))
    }

    private var compass: some View {
        VStack {
            HStack {
                Spacer()
                ZStack {
                    Circle()
                        .fill(Color(red: 0.96, green: 0.90, blue: 0.72).opacity(0.88))
                        .frame(width: 46, height: 46)
                    Circle()
                        .stroke(Color(red: 0.55, green: 0.38, blue: 0.18), lineWidth: 2)
                        .frame(width: 46, height: 46)
                    Text("N")
                        .font(.caption2.bold())
                        .foregroundStyle(Color(red: 0.55, green: 0.22, blue: 0.18))
                        .offset(y: -14)
                    Capsule()
                        .fill(Color(red: 0.78, green: 0.28, blue: 0.24))
                        .frame(width: 4, height: 16)
                        .offset(y: -4)
                    Capsule()
                        .fill(Color(red: 0.28, green: 0.32, blue: 0.38))
                        .frame(width: 4, height: 16)
                        .offset(y: 6)
                }
                .padding(.trailing, 18)
                .padding(.top, 16)
            }
            Spacer()
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
