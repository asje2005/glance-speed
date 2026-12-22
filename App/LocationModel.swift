import CoreLocation
import Foundation

@MainActor
final class LocationModel: NSObject, ObservableObject {
    enum Status: Equatable { case waiting, denied, reducedAccuracy, weak, ready }

    @Published private(set) var authorization: CLAuthorizationStatus
    @Published private(set) var preciseLocation: Bool
    @Published private(set) var lastLocation: CLLocation?
    @Published private(set) var direction: String?
    @Published private(set) var degrees: String?
    @Published private(set) var directionIsLive = false

    private let manager: CLLocationManager
    private var running = false
    /// Screenshot mode only: treats the reading as fresh forever.
    private var frozenReading = false

    override init() {
        let manager = CLLocationManager()
        self.manager = manager
        self.authorization = manager.authorizationStatus
        self.preciseLocation = manager.accuracyAuthorization == .fullAccuracy
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.activityType = .automotiveNavigation
        manager.distanceFilter = kCLDistanceFilterNone
        manager.pausesLocationUpdatesAutomatically = false
    }

    func start() {
        running = true
        // The unit tests launch the app too; don't ask for location there.
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else { return }
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        default:
            break
        }
    }

    /// Stops GPS and forgets the last reading, so reopening never flashes an old speed.
    func stop() {
        running = false
        manager.stopUpdatingLocation()
        lastLocation = nil
        directionIsLive = false
    }

    func receive(_ location: CLLocation) {
        lastLocation = location
        if location.speed >= liveDirectionSpeed, let text = directionText(course: location.course) {
            direction = text
            degrees = degreesText(course: location.course)
            directionIsLive = true
        } else {
            directionIsLive = false
        }
    }

    func text(unit: SpeedUnit, now: Date = Date()) -> String {
        guard let location = lastLocation else { return "--" }
        return speedText(
            metersPerSecond: location.speed,
            accuracy: location.speedAccuracy,
            age: frozenReading ? 0 : now.timeIntervalSince(location.timestamp),
            unit: unit
        )
    }

    /// Speed as a number for gauges. Nil when the text is "--".
    func value(unit: SpeedUnit, now: Date = Date()) -> Int? {
        Int(text(unit: unit, now: now))
    }

    func status(now: Date = Date()) -> Status {
        switch authorization {
        case .denied, .restricted: return .denied
        case .notDetermined: return .waiting
        default: break
        }
        if !preciseLocation { return .reducedAccuracy }
        guard lastLocation != nil else { return .waiting }
        return text(unit: .mph, now: now) == "--" ? .weak : .ready
    }

    fileprivate func updateAuthorization() {
        guard !frozenReading else { return }
        authorization = manager.authorizationStatus
        preciseLocation = manager.accuracyAuthorization == .fullAccuracy
        if running, authorization == .authorizedWhenInUse || authorization == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    #if DEBUG
    /// Used by the screenshot step in the test workflow only.
    func showDemo(metersPerSecond: Double, course: Double) {
        authorization = .authorizedWhenInUse
        preciseLocation = true
        let location = CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 43.1, longitude: -78.9),
            altitude: 0, horizontalAccuracy: 5, verticalAccuracy: 5,
            course: course, courseAccuracy: 5,
            speed: metersPerSecond, speedAccuracy: 0.5,
            timestamp: Date()
        )
        frozenReading = true
        receive(location)
    }
    #endif
}

extension LocationModel: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in self.updateAuthorization() }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        Task { @MainActor in
            guard self.running else { return }
            self.receive(latest)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Lost signal shows as "--" on its own once the last reading is 3 seconds old.
    }
}
