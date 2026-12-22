import XCTest
@testable import GlanceSpeed

final class SpeedFormatTests: XCTestCase {
    func testSpeedText() {
        XCTAssertEqual(speedText(metersPerSecond: 25.48, accuracy: 1, age: 0, unit: .mph), "57")
        XCTAssertEqual(speedText(metersPerSecond: 31.39, accuracy: 1, age: 0, unit: .kph), "113")
        XCTAssertEqual(speedText(metersPerSecond: 0.5, accuracy: 1, age: 0, unit: .mph), "0")
        XCTAssertEqual(speedText(metersPerSecond: -1, accuracy: 1, age: 0, unit: .mph), "--")
        XCTAssertEqual(speedText(metersPerSecond: 20, accuracy: -1, age: 0, unit: .mph), "--")
        XCTAssertEqual(speedText(metersPerSecond: 20, accuracy: 1, age: 3.1, unit: .mph), "--")
        XCTAssertEqual(speedText(metersPerSecond: 20, accuracy: 1, age: 2.9, unit: .mph), "45")
    }

    func testDirectionText() {
        XCTAssertEqual(directionText(course: 315), "NW")
        XCTAssertEqual(directionText(course: 350), "N")
        XCTAssertEqual(directionText(course: 0), "N")
        XCTAssertEqual(directionText(course: 90), "E")
        XCTAssertEqual(directionText(course: 200), "S")
        XCTAssertNil(directionText(course: -1))
        XCTAssertEqual(degreesText(course: 315.4), "315°")
        XCTAssertEqual(degreesText(course: 359.6), "0°")
    }

    func testDisplayStyleWraps() {
        XCTAssertEqual(DisplayStyle.dash.moved(by: 1), .gauge)
        XCTAssertEqual(DisplayStyle.drum.moved(by: 1), .dash)
        XCTAssertEqual(DisplayStyle.dash.moved(by: -1), .drum)
    }
}
