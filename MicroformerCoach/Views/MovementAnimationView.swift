import SwiftUI

/// A lightweight, fully procedural carriage/spring diagram used as a stand-in
/// for real movement footage. It animates a carriage sliding along a rail with
/// a coil spring that stretches/compresses, tinted and paced by movement type.
struct MovementAnimationView: View {
    var movementType: MovementType
    var side: Side
    var springTension: Int
    /// When false the carriage rests (used while paused).
    var isActive: Bool

    @State private var phase: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let railY = h * 0.62
            let carriageW = w * 0.30
            let travel = w * 0.34
            // Carriage slides between left rest and the travel extent.
            let x = (w * 0.30) + travel * phase

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(LinearGradient(
                        colors: [movementType.accent.opacity(0.22), Color.black.opacity(0.25)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))

                // Rail
                Capsule()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: w * 0.84, height: 6)
                    .position(x: w * 0.5, y: railY + carriageW * 0.32)

                // Spring coil between the fixed front bracket and the carriage.
                SpringShape(coils: 6 + springTension)
                    .stroke(movementType.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: max(x - w * 0.12 - carriageW * 0.5, 8), height: 26)
                    .position(x: (w * 0.12 + (x - carriageW * 0.5)) / 2, y: railY)

                // Front fixed bracket
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.5))
                    .frame(width: 8, height: 40)
                    .position(x: w * 0.12, y: railY)

                // Carriage with a body-figure glyph indicating the movement.
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(movementType.accent.opacity(0.9))
                    Image(systemName: movementType.systemImage)
                        .font(.system(size: carriageW * 0.42, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: carriageW, height: carriageW * 0.72)
                .position(x: x, y: railY)
                .shadow(radius: 6, y: 3)

                // Side indicator
                if let badge = side.shortBadge {
                    Text(badge)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(Circle().fill(movementType.accent))
                        .position(x: w - 26, y: 26)
                }
            }
        }
        .onAppear { restartAnimation() }
        .onChange(of: isActive) { _, _ in restartAnimation() }
        .onChange(of: movementType) { _, _ in restartAnimation() }
        .accessibilityLabel("\(movementType.displayName) movement animation")
    }

    private func restartAnimation() {
        // Reset then drive a continuous back-and-forth slide while active.
        phase = 0
        guard isActive else { return }
        let period = period(for: movementType)
        withAnimation(.easeInOut(duration: period).repeatForever(autoreverses: true)) {
            phase = 1
        }
    }

    /// Slow Lagree tempo: cores/obliques move slowest, lunges a touch quicker.
    private func period(for type: MovementType) -> Double {
        switch type {
        case .core, .obliques, .plank: return 2.6
        case .lunge, .glute: return 2.0
        case .arms: return 1.6
        case .innerThigh: return 2.2
        case .generic: return 2.2
        }
    }
}

/// A simple horizontal coil-spring path.
private struct SpringShape: Shape {
    var coils: Int

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let midY = rect.midY
        let segment = rect.width / CGFloat(max(coils, 1))
        p.move(to: CGPoint(x: rect.minX, y: midY))
        for i in 0..<max(coils, 1) {
            let x0 = rect.minX + segment * CGFloat(i)
            p.addLine(to: CGPoint(x: x0 + segment * 0.25, y: rect.minY))
            p.addLine(to: CGPoint(x: x0 + segment * 0.75, y: rect.maxY))
            p.addLine(to: CGPoint(x: x0 + segment, y: midY))
        }
        return p
    }
}
