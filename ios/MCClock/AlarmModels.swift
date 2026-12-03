import Foundation

struct AlarmModel: Codable, Identifiable, Equatable {
    var id: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var hour: Int = 7
    var minute: Int = 0
    var label: String = ""
    var enabled: Bool = true
    var days: Int = 0
    var snoozeMinutes: Int = 10
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, hour, minute, label, enabled, days, snoozeMinutes, createdAt
    }

    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(Int64.self, forKey: .id) ?? Int64(Date().timeIntervalSince1970 * 1000)
        hour = try container.decodeIfPresent(Int.self, forKey: .hour) ?? 7
        minute = try container.decodeIfPresent(Int.self, forKey: .minute) ?? 0
        label = try container.decodeIfPresent(String.self, forKey: .label) ?? ""
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? true
        days = try container.decodeIfPresent(Int.self, forKey: .days) ?? 0
        snoozeMinutes = try container.decodeIfPresent(Int.self, forKey: .snoozeMinutes) ?? 10
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
    }

    var isSpentOneTime: Bool {
        days == 0 && nextTriggerDate(from: createdAt) <= Date()
    }

    func nextTriggerDate(from date: Date = Date()) -> Date {
        let calendar = Calendar.current
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: date) else { continue }
            var components = calendar.dateComponents([.year, .month, .day, .weekday], from: day)
            components.hour = hour
            components.minute = minute
            components.second = 0
            guard let candidate = calendar.date(from: components), candidate > date else { continue }
            let bit = 1 << ((components.weekday ?? 1) - 1)
            if days == 0 || (days & bit) != 0 { return candidate }
        }
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: date) ?? date.addingTimeInterval(86400)
        var components = calendar.dateComponents([.year, .month, .day], from: tomorrow)
        components.hour = hour
        components.minute = minute
        components.second = 0
        return calendar.date(from: components) ?? tomorrow
    }

    var timeText: String {
        String(format: "%02d:%02d", hour, minute)
    }

    var daysText: String {
        if days == 0 { return "Once" }
        let names = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
        let selected = (0..<7).compactMap { (days & (1 << $0)) != 0 ? names[$0] : nil }
        return selected.isEmpty ? "Once" : selected.joined(separator: " ")
    }
}

final class AlarmStore: ObservableObject {
    @Published private(set) var alarms: [AlarmModel] = []
    private let key = "alarms-json"

    init() {
        load()
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([AlarmModel].self, from: data) else {
            alarms = []
            return
        }
        var migrated = decoded
        for index in migrated.indices where migrated[index].isSpentOneTime && migrated[index].enabled {
            migrated[index].enabled = false
        }
        alarms = migrated
        if migrated != decoded { persist() }
    }

    func save(_ alarm: AlarmModel) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index] = alarm
        } else {
            alarms.append(alarm)
        }
        persist()
    }

    func delete(_ alarm: AlarmModel) {
        alarms.removeAll { $0.id == alarm.id }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

enum TimerStorage {
    private static let endAtKey = "timer-end-at"
    private static let remainingKey = "timer-remaining-ms"
    private static let runningKey = "timer-running"

    static var endAt: Date? {
        get {
            let value = UserDefaults.standard.double(forKey: endAtKey)
            return value > 0 ? Date(timeIntervalSince1970: value) : nil
        }
        set { UserDefaults.standard.set(newValue?.timeIntervalSince1970 ?? 0, forKey: endAtKey) }
    }

    static var remainingMilliseconds: Int64 {
        get { Int64(UserDefaults.standard.double(forKey: remainingKey)) }
        set { UserDefaults.standard.set(Double(newValue), forKey: remainingKey) }
    }

    static var running: Bool {
        get { UserDefaults.standard.bool(forKey: runningKey) }
        set { UserDefaults.standard.set(newValue, forKey: runningKey) }
    }

    static func reset() {
        endAt = nil
        remainingMilliseconds = 0
        running = false
    }
}
