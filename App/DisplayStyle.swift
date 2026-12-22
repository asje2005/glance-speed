import SwiftUI

enum DisplayStyle: String, CaseIterable, Identifiable {
    case dash, gauge, drum

    var id: String { rawValue }

    var name: String {
        switch self {
        case .dash: return "Digital dash"
        case .gauge: return "Gauge arc"
        case .drum: return "Rolling drum"
        }
    }

    /// The next display left or right, wrapping around.
    func moved(by step: Int) -> DisplayStyle {
        let all = DisplayStyle.allCases
        let index = all.firstIndex(of: self) ?? 0
        let count = all.count
        return all[((index + step) % count + count) % count]
    }
}

enum Palette {
    static let teal = Color(red: 0.20, green: 0.92, blue: 0.86)
    static let amber = Color(red: 1.0, green: 0.72, blue: 0.20)
    static let dim = Color.white.opacity(0.45)
}

/// What every display needs to draw the speed.
struct Readout {
    let text: String
    let value: Int?
    let unit: SpeedUnit
}

struct SpeedDisplay: View {
    let style: DisplayStyle
    let readout: Readout

    var body: some View {
        switch style {
        case .dash: DashDisplay(readout: readout)
        case .gauge: GaugeDisplay(readout: readout)
        case .drum: DrumDisplay(readout: readout)
        }
    }
}
