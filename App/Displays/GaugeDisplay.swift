import SwiftUI

/// Display B: bold slanted numbers inside a speedometer arc whose tick marks light up.
struct GaugeDisplay: View {
    let readout: Readout

    private var maxValue: Int { readout.unit == .mph ? 140 : 220 }
    private let startAngle = 150.0   // degrees, lower left
    private let sweep = 240.0        // degrees, clockwise over the top

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height * 1.15)
            ZStack {
                Canvas { context, size in
                    drawTicks(in: context, size: size)
                }
                .frame(width: side, height: side)

                VStack(spacing: 0) {
                    Text(readout.text)
                        .font(.system(size: side * 0.36, weight: .heavy, design: .rounded).italic())
                        .monospacedDigit()
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                    Text(readout.unit.label)
                        .font(.system(size: side * 0.08, weight: .bold, design: .rounded))
                        .foregroundColor(Palette.amber)
                }
                .frame(width: side * 0.62)
                .offset(y: side * 0.04)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(readout.text) \(readout.unit.label)")
    }

    private func drawTicks(in context: GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radius = min(size.width, size.height) / 2 - 4
        let speed = readout.value ?? -1
        let step = 5
        for tick in stride(from: 0, through: maxValue, by: step) {
            let major = tick % 20 == 0
            let fraction = Double(tick) / Double(maxValue)
            let angle = CGFloat((startAngle + sweep * fraction) * .pi / 180)
            let outer = radius
            let inner = radius - (major ? radius * 0.14 : radius * 0.07)
            var line = Path()
            line.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
            line.addLine(to: CGPoint(x: center.x + cos(angle) * outer, y: center.y + sin(angle) * outer))
            let lit = tick <= speed && speed > 0
            let color = lit ? Palette.amber : Color.white.opacity(0.22)
            context.stroke(line, with: .color(color), style: StrokeStyle(lineWidth: major ? 4 : 2, lineCap: .round))

            if major {
                let labelRadius = radius * 0.74
                let point = CGPoint(x: center.x + cos(angle) * labelRadius, y: center.y + sin(angle) * labelRadius)
                let label = Text("\(tick)")
                    .font(.system(size: radius * 0.09, weight: .semibold, design: .rounded))
                    .foregroundColor(lit ? Palette.amber : Color.white.opacity(0.45))
                context.draw(label, at: point)
            }
        }
    }
}
