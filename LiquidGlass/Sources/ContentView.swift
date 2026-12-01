import SwiftUI

struct ContentView: View {
    @State private var expanded = false
    @State private var shape = 0
    @State private var hue = 0.55
    @Namespace private var ns
    private let icons = ["circle.fill", "circle.dotted", "square.fill", "capsule.fill"]

    var body: some View {
        ZStack {
            AuroraBackground().ignoresSafeArea()
            SceneContainer(shape: shape, hue: hue).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("Liquid Glass")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28).padding(.vertical, 14)
                    .glassEffect(.regular, in: .capsule)
                Spacer()
                Slider(value: $hue)
                    .tint(.white)
                    .padding(.horizontal, 22).padding(.vertical, 16)
                    .glassEffect(.regular.tint(.white.opacity(0.08)), in: .capsule)
                controls
            }
            .padding()
        }
    }

    private var controls: some View {
        GlassEffectContainer(spacing: 24) {
            HStack(spacing: 14) {
                if expanded {
                    ForEach(icons.indices, id: \.self) { i in
                        glassButton(icons[i], id: i) { shape = i }
                    }
                }
                glassButton(expanded ? "xmark" : "cube.transparent", id: "toggle") {
                    withAnimation(.bouncy(duration: 0.6)) { expanded.toggle() }
                }
            }
        }
    }

    private func glassButton<ID: Hashable>(_ icon: String, id: ID, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2).foregroundStyle(.white)
                .frame(width: 58, height: 58)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .glassEffectID(id, in: ns)
    }
}

struct AuroraBackground: View {
    private func p(_ x: Float, _ y: Float) -> SIMD2<Float> { SIMD2(x, y) }
    var body: some View {
        TimelineView(.animation) { ctx in
            let t = Float(ctx.date.timeIntervalSinceReferenceDate)
            let points: [SIMD2<Float>] = [
                p(0, 0), p(0.5, 0), p(1, 0),
                p(0, 0.5 + 0.1 * sin(t)), p(0.5 + 0.15 * sin(t * 0.7), 0.5 + 0.15 * cos(t * 0.9)), p(1, 0.5 + 0.1 * cos(t)),
                p(0, 1), p(0.5, 1), p(1, 1)
            ]
            let colors: [Color] = [.indigo, .purple, .blue, .cyan, .pink, .indigo, .black, .blue, .teal]
            MeshGradient(width: 3, height: 3, points: points, colors: colors)
        }
    }
}
