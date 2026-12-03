import Foundation

enum ClockUtilities {
    static func localTimeText(_ date: Date, includeSeconds: Bool) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = includeSeconds ? (uses24HourClock() ? "HH:mm:ss" : "h:mm:ss a") : (uses24HourClock() ? "HH:mm" : "h:mm a")
        return formatter.string(from: date)
    }

    static func uses24HourClock() -> Bool {
        let template = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: Locale.current) ?? "HH"
        return !template.contains("a")
    }

    static func nextMinute(after date: Date = Date()) -> Date {
        let interval = date.timeIntervalSince1970
        return Date(timeIntervalSince1970: floor(interval / 60.0) * 60.0 + 60.0)
    }
}
