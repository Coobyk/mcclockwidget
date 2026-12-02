import SwiftUI
import WidgetKit

struct ClockEntry: TimelineEntry {
    let date: Date
    let frameName: String
    let accessibilityTime: String
}

struct ClockProvider: TimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        entry(for: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (ClockEntry) -> Void) {
        completion(entry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ClockEntry>) -> Void) {
        let start = Calendar.current.dateInterval(of: .minute, for: Date())?.start ?? Date()
        let entries = (0..<240).compactMap { offset -> ClockEntry? in
            guard let date = Calendar.current.date(byAdding: .minute, value: offset, to: start) else { return nil }
            return entry(for: date)
        }
        completion(Timeline(entries: entries, policy: .after(start.addingTimeInterval(240 * 60))))
    }

    private func entry(for date: Date) -> ClockEntry {
        ClockEntry(
            date: date,
            frameName: MinecraftTime.frameImageName(for: date),
            accessibilityTime: ClockUtilities.localTimeText(date, includeSeconds: false)
        )
    }
}

struct MCClockWidgetView: View {
    let entry: ClockEntry

    var body: some View {
        Image(entry.frameName)
            .resizable()
            .interpolation(.none)
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityLabel(entry.accessibilityTime)
            .widgetURL(URL(string: "mcclock://open"))
            .containerBackground(.clear, for: .widget)
    }
}

@main
struct MCClockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.coobyk.mc.clock.widget", provider: ClockProvider()) { entry in
            MCClockWidgetView(entry: entry)
        }
        .configurationDisplayName("Minecraft Clock")
        .description("Shows the time as Minecraft's clock dial.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge])
    }
}
