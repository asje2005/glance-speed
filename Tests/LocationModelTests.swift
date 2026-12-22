import CoreLocation
import XCTest
@testable import GlanceSpeed

@MainActor
final class LocationModelTests: XCTestCase {
    private func reading(speed: Double, course: Double, at time: Date) -> CLLocation {
        CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 43.1, longitude: -78.9),
            altitude: 0, horizontalAccuracy: 5, verticalAccuracy: 5,
            course: course, courseAccuracy: 5,
            speed: speed, speedAccuracy: 0.5,
            timestamp: time)
    }

    func testFreshReadingShowsSpeed() {
        let model = LocationModel()
        let now = Date()
        model.receive(reading(speed: 25.48, course: 315, at: now))
        XCTAssertEqual(model.text(unit: .mph, now: now.addingTimeInterval(1)), "57")
        XCTAssertEqual(model.direction, "NW")
        XCTAssertEqual(model.degrees, "315°")
        XCTAssertTrue(model.directionIsLive)
    }

    func testLostSignalShowsDashes() {
        let model = LocationModel()
        let now = Date()
        model.receive(reading(speed: 25, course: 90, at: now))
        XCTAssertEqual(model.text(unit: .mph, now: now.addingTimeInterval(4)), "--")
        XCTAssertNil(model.value(unit: .mph, now: now.addingTimeInterval(4)))
    }

    func testStopClearsReading() {
        let model = LocationModel()
        let now = Date()
        model.receive(reading(speed: 25, course: 90, at: now))
        model.stop()
        XCTAssertEqual(model.text(unit: .mph, now: now), "--")
    }

    func testSlowSpeedKeepsLastDirection() {
        let model = LocationModel()
        let now = Date()
        model.receive(reading(speed: 20, course: 90, at: now))
        model.receive(reading(speed: 1, course: 200, at: now.addingTimeInterval(1)))
        XCTAssertEqual(model.direction, "E")
        XCTAssertFalse(model.directionIsLive)
    }
}
