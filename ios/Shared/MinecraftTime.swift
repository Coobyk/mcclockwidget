import Foundation

enum MinecraftTime {
    static let dayTicks = 24_000.0
    static let sunriseTick = 0.0
    static let sunsetTick = 12_000.0

    static func timeOfDay(_ dayTimeTicks: Double) -> Double {
        let d = frac(dayTimeTicks / dayTicks - 0.25)
        let e = 0.5 - cos(d * .pi) / 2.0
        return d + (e - d) / 3.0
    }

    static func clockPredicate(_ dayTimeTicks: Double) -> Double {
        frac(timeOfDay(dayTimeTicks))
    }

    static func clockFrame(_ dayTimeTicks: Double) -> Int {
        min(63, max(0, Int(floor(clockPredicate(dayTimeTicks) * 64.0))))
    }

    static func dayTime(for date: Date) -> Double {
        let components = Calendar.current.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
        let seconds = Double((components.hour ?? 0) * 3_600 + (components.minute ?? 0) * 60 + (components.second ?? 0))
            + Double(components.nanosecond ?? 0) / 1_000_000_000.0
        let ticks = seconds / 86_400.0 * dayTicks - 6_000.0
        return modulo(ticks, dayTicks)
    }

    static func frame(for date: Date) -> Int {
        clockFrame(dayTime(for: date))
    }

    static func frameImageName(for date: Date) -> String {
        String(format: "clock_%02d", frame(for: date))
    }

    static func worldClockText(_ dayTimeTicks: Double) -> String {
        let minutes = modulo(dayTimeTicks / dayTicks * 1440.0 + 360.0, 1440.0)
        return String(format: "%02d:%02d", Int(minutes / 60.0), Int(minutes.truncatingRemainder(dividingBy: 60.0)))
    }

    enum Phase: String {
        case sunrise = "Sunrise"
        case day = "Day"
        case sunset = "Sunset"
        case night = "Night"
    }

    static func phase(_ dayTimeTicks: Double) -> Phase {
        switch dayTimeTicks {
        case ..<1_100: return .sunrise
        case ..<11_700: return .day
        case ..<13_300: return .sunset
        case ..<22_800: return .night
        default: return .sunrise
        }
    }

    private static func frac(_ value: Double) -> Double {
        value - floor(value)
    }

    private static func modulo(_ value: Double, _ modulus: Double) -> Double {
        value.truncatingRemainder(dividingBy: modulus).advanced(by: modulus).truncatingRemainder(dividingBy: modulus)
    }
}
