import SwiftUI

/// Display A: teal seven-segment digits with the unlit segments faintly visible.
struct DashDisplay: View {
    let readout: Readout

    private var characters: [Character] { Array(readout.text) }

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(max(characters.count, 1))
            let labelHeight = geo.size.height * 0.14
            let maxDigitHeight = geo.size.height - labelHeight - 8
            let spacing = maxDigitHeight * 0.12
            // Each digit is 0.56 times as wide as it is tall.
            let byWidth = (geo.size.width - spacing * (count - 1)) / (count * 0.56)
            let digitHeight = min(maxDigitHeight, byWidth)
            VStack(spacing: 8) {
                HStack(spacing: spacing) {
                    ForEach(Array(characters.enumerated()), id: \.offset) { _, character in
                        SevenSegmentDigit(character: character)
                            .frame(width: digitHeight * 0.56, height: digitHeight)
                    }
                }
                Text(readout.unit.label)
                    .font(.system(size: labelHeight * 0.8, weight: .bold, design: .rounded))
                    .foregroundColor(Palette.teal.opacity(0.85))
                    .frame(height: labelHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(readout.text) \(readout.unit.label)")
    }
}

struct SevenSegmentDigit: View {
    let character: Character

    var body: some View {
        ZStack {
            SegmentShape(segments: SegmentShape.all).fill(Palette.teal.opacity(0.07))
            SegmentShape(segments: SegmentShape.lit(for: character))
                .fill(Palette.teal)
                .shadow(color: Palette.teal.opacity(0.6), radius: 6)
        }
    }
}

/// Draws the chosen segments of a seven-segment digit. Segments are named a to g:
/// a top, b top right, c bottom right, d bottom, e bottom left, f top left, g middle.
struct SegmentShape: Shape {
    let segments: Set<Character>

    static let all: Set<Character> = Set("abcdefg")

    static func lit(for character: Character) -> Set<Character> {
        switch character {
        case "0": return Set("abcdef")
        case "1": return Set("bc")
        case "2": return Set("abged")
        case "3": return Set("abgcd")
        case "4": return Set("fgbc")
        case "5": return Set("afgcd")
        case "6": return Set("afgedc")
        case "7": return Set("abc")
        case "8": return all
        case "9": return Set("abcdfg")
        case "-": return Set("g")
        default: return []
        }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let t = w * 0.19          // segment thickness
        let gap = t * 0.16
        let half = t / 2
        let left = rect.minX + half
        let right = rect.maxX - half
        let top = rect.minY + half
        let middle = rect.midY
        let bottom = rect.maxY - half

        func horizontal(_ y: CGFloat) -> Path {
            let x0 = left + gap
            let x1 = right - gap
            var p = Path()
            p.move(to: CGPoint(x: x0, y: y))
            p.addLine(to: CGPoint(x: x0 + half, y: y - half))
            p.addLine(to: CGPoint(x: x1 - half, y: y - half))
            p.addLine(to: CGPoint(x: x1, y: y))
            p.addLine(to: CGPoint(x: x1 - half, y: y + half))
            p.addLine(to: CGPoint(x: x0 + half, y: y + half))
            p.closeSubpath()
            return p
        }

        func vertical(_ x: CGFloat, from y0: CGFloat, to y1: CGFloat) -> Path {
            let a = y0 + gap
            let b = y1 - gap
            var p = Path()
            p.move(to: CGPoint(x: x, y: a))
            p.addLine(to: CGPoint(x: x + half, y: a + half))
            p.addLine(to: CGPoint(x: x + half, y: b - half))
            p.addLine(to: CGPoint(x: x, y: b))
            p.addLine(to: CGPoint(x: x - half, y: b - half))
            p.addLine(to: CGPoint(x: x - half, y: a + half))
            p.closeSubpath()
            return p
        }

        var path = Path()
        if segments.contains("a") { path.addPath(horizontal(top)) }
        if segments.contains("g") { path.addPath(horizontal(middle)) }
        if segments.contains("d") { path.addPath(horizontal(bottom)) }
        if segments.contains("f") { path.addPath(vertical(left, from: top, to: middle)) }
        if segments.contains("b") { path.addPath(vertical(right, from: top, to: middle)) }
        if segments.contains("e") { path.addPath(vertical(left, from: middle, to: bottom)) }
        if segments.contains("c") { path.addPath(vertical(right, from: middle, to: bottom)) }
        return path
    }
}
