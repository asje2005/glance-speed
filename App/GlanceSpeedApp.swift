import SwiftUI
import UIKit

@main
struct GlanceSpeedApp: App {
    @StateObject private var model = LocationModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            SpeedView(model: model, startsGPS: !Demo.isOn)
                .onAppear { Demo.apply(to: model) }
        }
        .onChange(of: scenePhase) { phase in
            let active = phase == .active
            // Keep the screen on only while the app is open.
            UIApplication.shared.isIdleTimerDisabled = active
            guard !Demo.isOn else { return }
            if active { model.start() } else { model.stop() }
        }
    }
}

/// Screenshot mode for the test workflow: launch with `-demoSpeed 25.48 -demoCourse 315`.
enum Demo {
    static var speed: Double? {
        UserDefaults.standard.string(forKey: "demoSpeed").flatMap(Double.init)
    }

    static var isOn: Bool {
        #if DEBUG
        return speed != nil
        #else
        return false
        #endif
    }

    @MainActor
    static func apply(to model: LocationModel) {
        #if DEBUG
        guard let speed else { return }
        let course = UserDefaults.standard.string(forKey: "demoCourse").flatMap(Double.init) ?? 315
        model.showDemo(metersPerSecond: speed, course: course)
        #endif
    }
}
