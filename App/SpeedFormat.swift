import Foundation

enum SpeedUnit: String, CaseIterable, Identifiable {
    case mph, kph

    var id: String { rawValue }
    var label: String { self == .mph ? "MPH" : "KPH" }
    /// Multiply meters per second by this to get the unit.
    var factor: Double { self == .mph ? 2.2369362921 : 3.6 }
}

/// Below this (about 1.5 mph) the speed shows 0, so it doesn't flicker while parked.
let parkedSpeedLimit: Double = 0.67
/// A reading older than this is treated as lost signal.
let staleAfter: TimeInterval = 3.0
/// GPS can only tell direction at and above this speed (about 5 mph).
let liveDirectionSpeed: Double = 2.2

/// Turns a GPS speed into the text on screen. "--" means the speed can't be trusted.
func speedText(metersPerSecond: Double, accuracy: Double, age: TimeInterval, unit: SpeedUnit) -> String {
    guard metersPerSecond >= 0, accuracy >= 0, age >= 0, age <= staleAfter else { return "--" }
    if metersPerSecond < parkedSpeedLimit { return "0" }
    let value = Int((metersPerSecond * unit.factor).rounded())
    return String(min(value, 999))
}

private let compassPoints = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]

/// Eight compass points, 45 degrees each. Nil when GPS has no course.
func directionText(course: Double) -> String? {
    guard course >= 0, course.isFinite else { return nil }
    let normalized = course.truncatingRemainder(dividingBy: 360)
    let index = Int((normalized + 22.5) / 45) % 8
    return compassPoints[index]
}

/// Whole degrees for the heading, such as "315°".
func degreesText(course: Double) -> String? {
    guard course >= 0, course.isFinite else { return nil }
    let whole = Int(course.rounded()) % 360
    return "\(whole)°"
}
