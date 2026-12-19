import SwiftUI

struct MoonDiscView: View {
    let phaseFraction: Double // 0 = New, 0.5 = Full, 1 = New
    var size: CGFloat = 76

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.92, green: 0.79, blue: 0.39).opacity(0.14))
                .frame(width: size * 1.14, height: size * 1.14)

            Canvas { context, canvasSize in
                let rect = CGRect(origin: .zero, size: canvasSize)
                let center = CGPoint(x: rect.midX, y: rect.midY)
                let radius = min(rect.width, rect.height) * 0.46
                let discRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)

                // Dark lunar disc
                context.fill(Path(ellipseIn: discRect), with: .color(Color(red: 0.08, green: 0.13, blue: 0.24)))

                // Lit lunar hemisphere clipped inside disc
                var clipped = context
                clipped.clip(to: Path(ellipseIn: discRect))

                let f = phaseFraction.truncatingRemainder(dividingBy: 1.0)
                let norm = f < 0 ? f + 1.0 : f
                let illumination = 0.5 * (1.0 - cos(2.0 * .pi * norm))
                let isWaxing = norm <= 0.5

                let litGradient = Gradient(colors: [
                    Color(red: 1.0, green: 0.97, blue: 0.89),
                    Color(red: 0.85, green: 0.81, blue: 0.71),
                    Color(red: 0.62, green: 0.59, blue: 0.52)
                ])

                let shading = GraphicsContext.Shading.radialGradient(
                    litGradient,
                    center: CGPoint(x: center.x - radius * 0.2, y: center.y - radius * 0.2),
                    startRadius: radius * 0.05,
                    endRadius: radius * 1.1
                )

                // Fill right (waxing) or left (waning) half
                let halfRect = isWaxing
                    ? CGRect(x: center.x, y: center.y - radius, width: radius, height: radius * 2)
                    : CGRect(x: center.x - radius, y: center.y - radius, width: radius, height: radius * 2)
                if illumination > 0.02 {
                    clipped.fill(Path(halfRect), with: shading)

                    // Subtle craters
                    let craters: [(CGFloat, CGFloat, CGFloat)] = [(-0.25, -0.18, 0.12), (0.20, 0.22, 0.16), (-0.12, 0.36, 0.08)]
                    for (dx, dy, dr) in craters {
                        let cRect = CGRect(
                            x: center.x + dx * radius - dr * radius,
                            y: center.y + dy * radius - dr * radius,
                            width: dr * radius * 2,
                            height: dr * radius * 2
                        )
                        clipped.fill(Path(ellipseIn: cRect), with: .color(Color.black.opacity(0.08)))
                    }

                    // Terminator ellipse to create crescent vs gibbous shape
                    let termWidth = abs(1.0 - 2.0 * illumination) * radius * 2
                    let termRect = CGRect(
                        x: center.x - termWidth * 0.5,
                        y: center.y - radius,
                        width: termWidth,
                        height: radius * 2
                    )
                    if illumination > 0.5 {
                        clipped.fill(Path(ellipseIn: termRect), with: shading)
                    } else {
                        clipped.fill(Path(ellipseIn: termRect), with: .color(Color(red: 0.08, green: 0.13, blue: 0.24)))
                    }
                }
            }
            .frame(width: size, height: size)
        }
    }
}
