import SwiftUI

private func frac(_ x: Double) -> Double { x - floor(x) }
private func wrap(_ x: Double, _ m: Double) -> Double {
    guard m > 0 else { return 0 }
    let v = x.truncatingRemainder(dividingBy: m)
    return v < 0 ? v + m : v
}

struct WeatherOverlay: View {
    let effect: WeatherEffect

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: effect == .none)) { timeline in
            Canvas { context, size in
                guard effect != .none, size.width > 0, size.height > 0 else { return }
                let t = timeline.date.timeIntervalSinceReferenceDate

                switch effect {
                case .rain:
                    drawRain(context: &context, size: size, t: t, count: 90, speedScale: 1.0, opacity: 0.42)
                case .storm:
                    drawRain(context: &context, size: size, t: t, count: 140, speedScale: 1.6, opacity: 0.55)
                    if Int(t * 2.0) % 7 == 0 && frac(t * 2.0) < 0.08 {
                        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.white.opacity(0.07)))
                    }
                case .snow:
                    drawSnow(context: &context, size: size, t: t, count: 70)
                case .none:
                    break
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    private func drawRain(context: inout GraphicsContext, size: CGSize, t: Double,
                          count: Int, speedScale: Double, opacity: Double) {
        for i in 0..<count {
            let r1 = frac(sin(Double(i) * 12.9898) * 43758.5453)
            let r2 = frac(sin(Double(i) * 78.233) * 12543.123)
            let r3 = frac(sin(Double(i) * 39.425) * 9876.543)

            let span = Double(size.width) + 160
            let x = wrap(r1 * span + t * (110 + r2 * 90) * speedScale, span) - 80
            let y = wrap(r2 * Double(size.height) + t * (420 + r3 * 220) * speedScale, Double(size.height) + 40) - 20
            let length = 9 + r3 * 12

            var path = Path()
            path.move(to: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x - 3, y: y + length))
            context.stroke(path, with: .color(.white.opacity(opacity * (0.5 + 0.5 * r3))), lineWidth: 1.1)
        }
    }

    private func drawSnow(context: inout GraphicsContext, size: CGSize, t: Double, count: Int) {
        for i in 0..<count {
            let r1 = frac(sin(Double(i) * 12.9898) * 43758.5453)
            let r2 = frac(sin(Double(i) * 78.233) * 12543.123)
            let r3 = frac(sin(Double(i) * 39.425) * 9876.543)

            let radius = 1.0 + r3 * 2.2
            let x = wrap(r1 * Double(size.width) + sin(t * 0.7 + Double(i)) * 16, Double(size.width))
            let y = wrap(r2 * Double(size.height) + t * (16 + r3 * 34), Double(size.height))
            let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.45 + 0.45 * r3)))
        }
    }
}
