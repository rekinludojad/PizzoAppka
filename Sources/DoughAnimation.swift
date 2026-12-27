import SwiftUI

/// Rysunek etapu: dzieża przy wyrabianiu, kulki przy kulkowaniu, spokojny oddech ciasta przy odpoczynku.
struct DoughAnimation: View {
    var stage: Stage
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    let dough = Gradient(colors: [Color(red: 0.98, green: 0.92, blue: 0.78), Color(red: 0.80, green: 0.66, blue: 0.45)])

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            Canvas { g, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                let r = min(size.width, size.height) * 0.45
                func circle(_ p: CGPoint, _ rx: Double, _ ry: Double) -> Path {
                    Path(ellipseIn: CGRect(x: p.x - rx, y: p.y - ry, width: rx * 2, height: ry * 2))
                }
                func blob(_ p: CGPoint, _ rx: Double, _ ry: Double) {
                    g.fill(circle(p, rx, ry), with: .radialGradient(dough, center: CGPoint(x: p.x - rx / 3, y: p.y - ry / 3), startRadius: 0, endRadius: max(rx, ry) * 1.6))
                }
                switch stage {
                case .knead:
                    g.stroke(circle(c, r, r), with: .color(.gray), lineWidth: 6)
                    let a = t * 2
                    blob(CGPoint(x: c.x + cos(a) * r * 0.2, y: c.y + sin(a) * r * 0.2), r * (0.62 + 0.05 * sin(t * 5)), r * (0.62 - 0.05 * sin(t * 5)))
                    var hook = Path()
                    hook.move(to: c)
                    hook.addQuadCurve(to: CGPoint(x: c.x + cos(a * 2) * r * 0.6, y: c.y + sin(a * 2) * r * 0.6),
                        control: CGPoint(x: c.x + cos(a * 2 + 1) * r * 0.6, y: c.y + sin(a * 2 + 1) * r * 0.6))
                    g.stroke(hook, with: .color(.white.opacity(0.8)), style: StrokeStyle(lineWidth: 9, lineCap: .round))
                case .balling:
                    for i in 0..<3 {
                        let squash = 0.06 * sin(t * 4 + Double(i) * 2)
                        blob(CGPoint(x: c.x + Double(i - 1) * r * 1.1, y: c.y), r * (0.45 + squash), r * (0.45 - squash))
                    }
                default:
                    let breath = 1 + 0.03 * sin(t)
                    blob(c, r * 1.3 * breath, r * 0.7 * breath)
                }
            }
        }
        .frame(height: 160)
        .accessibilityHidden(true)
    }
}
