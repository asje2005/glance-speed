import SwiftUI

/// Display C: white numbers on dark rollers, like an old odometer.
struct DrumDisplay: View {
    let readout: Readout

    private var characters: [Character] { Array(readout.text) }

    var body: some View {
        GeometryReader { geo in
            let count = CGFloat(max(characters.count, 1))
            let labelHeight = geo.size.height * 0.13
            let maxHeight = geo.size.height - labelHeight - 10
            let spacing = maxHeight * 0.06
            // Each roller is 0.66 times as wide as it is tall.
            let byWidth = (geo.size.width - spacing * (count - 1)) / (count * 0.66)
            let height = min(maxHeight, byWidth)
            VStack(spacing: 10) {
                HStack(spacing: spacing) {
                    ForEach(Array(characters.enumerated()), id: \.offset) { _, character in
                        Roller(character: character)
                            .frame(width: height * 0.66, height: height)
                    }
                }
                Text(readout.unit.label)
                    .font(.system(size: labelHeight * 0.8, weight: .semibold, design: .monospaced))
                    .foregroundColor(Palette.dim)
                    .frame(height: labelHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(readout.text) \(readout.unit.label)")
    }
}

private struct Roller: View {
    let character: Character

    var body: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: geo.size.width * 0.12)
                    .fill(LinearGradient(
                        colors: [Color(white: 0.04), Color(white: 0.17), Color(white: 0.04)],
                        startPoint: .top, endPoint: .bottom))
                Text(String(character))
                    .font(.system(size: geo.size.height * 0.78, weight: .medium, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Rectangle()
                    .fill(Color.black.opacity(0.55))
                    .frame(height: max(1, geo.size.height * 0.008))
            }
        }
    }
}
