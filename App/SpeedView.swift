import SwiftUI
import UIKit

struct SpeedView: View {
    @ObservedObject var model: LocationModel
    var startsGPS = true

    @AppStorage("unit") private var unit: SpeedUnit = .mph
    @AppStorage("display") private var style: DisplayStyle = .dash
    @AppStorage("mirror") private var mirror = false

    @State private var controlsVisible = true
    @State private var hideTask: Task<Void, Never>?
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Refresh twice a second so lost GPS shows "--" without a new reading.
            TimelineView(.periodic(from: .now, by: 0.5)) { timeline in
                content(now: timeline.date)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { showControls() }
        .gesture(swipe)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .preferredColorScheme(.dark)
        .onAppear {
            if startsGPS { model.start() }
            showControls()
        }
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        let status = model.status(now: now)
        ZStack {
            switch status {
            case .denied:
                notice(title: "Location is off",
                       detail: "GlanceSpeed needs Location to show your speed. Turn it on in Settings.")
            case .reducedAccuracy:
                notice(title: "Turn on Precise Location",
                       detail: "Without it, the speed would be wrong. Settings > GlanceSpeed > Location > Precise Location.")
            default:
                readout(now: now)
            }

            VStack {
                // The direction moves to the right side when mirrored, so the badge swaps sides.
                HStack {
                    if mirror {
                        GPSBadge(status: status)
                        Spacer()
                    } else {
                        Spacer()
                        GPSBadge(status: status)
                    }
                }
                Spacer()
                if controlsVisible {
                    controls.transition(.opacity)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
    }

    /// The part that flips in mirror mode: direction and speed.
    private func readout(now: Date) -> some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(model.direction ?? "--")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                Text(model.degrees ?? "")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Spacer()
            }
            .foregroundColor(model.directionIsLive ? .white : Palette.dim)
            .opacity(model.direction == nil ? 0.4 : 1)
            .padding(.leading, 18)
            .padding(.top, 8)
            .accessibilityLabel("Heading \(model.direction ?? "unknown")")

            SpeedDisplay(style: style,
                         readout: Readout(text: model.text(unit: unit, now: now),
                                          value: model.value(unit: unit, now: now),
                                          unit: unit))
                .padding(.horizontal, 24)
                .padding(.bottom, controlsVisible ? 56 : 14)
        }
        .scaleEffect(x: mirror ? -1 : 1, y: 1)
        .animation(.easeInOut(duration: 0.25), value: controlsVisible)
    }

    private var controls: some View {
        HStack(spacing: 14) {
            Picker("Unit", selection: $unit) {
                ForEach(SpeedUnit.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
            .frame(width: 150)
            .onChange(of: unit) { _ in showControls() }

            Spacer()

            Button {
                style = style.moved(by: 1)
                showControls()
            } label: {
                Label(style.name, systemImage: "rectangle.on.rectangle")
            }
            .buttonStyle(.bordered)
            .tint(.white)

            Button {
                mirror.toggle()
                showControls()
            } label: {
                Label("Mirror", systemImage: "arrow.left.and.right")
            }
            .buttonStyle(.bordered)
            .tint(mirror ? Palette.teal : .gray)
        }
        .font(.callout.weight(.semibold))
    }

    private func notice(title: String, detail: String) -> some View {
        VStack(spacing: 14) {
            Text(title)
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Text(detail)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(Palette.dim)
                .frame(maxWidth: 440)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .buttonStyle(.borderedProminent)
            .tint(Palette.teal)
            .foregroundColor(.black)
        }
        .foregroundColor(.white)
    }

    /// Swipe left or right to change the display.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { value in
                let dx = value.translation.width
                guard abs(dx) > 60, abs(dx) > abs(value.translation.height) else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    style = style.moved(by: dx < 0 ? 1 : -1)
                }
                showControls()
            }
    }

    private func showControls() {
        withAnimation(.easeInOut(duration: 0.2)) { controlsVisible = true }
        hideTask?.cancel()
        hideTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.4)) { controlsVisible = false }
        }
    }
}

private struct GPSBadge: View {
    let status: LocationModel.Status

    private var label: String {
        switch status {
        case .ready: return "GPS"
        case .weak: return "GPS weak"
        case .waiting: return "Finding GPS"
        case .denied, .reducedAccuracy: return "GPS off"
        }
    }

    private var color: Color {
        switch status {
        case .ready: return Palette.teal
        case .weak, .waiting: return Palette.amber
        case .denied, .reducedAccuracy: return .red
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(Palette.dim)
            Circle().fill(color).frame(width: 9, height: 9)
        }
        .accessibilityElement(children: .combine)
    }
}
