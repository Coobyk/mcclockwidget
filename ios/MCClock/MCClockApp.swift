import SwiftUI

@main
struct MCClockApp: App {
    @StateObject private var alarmStore = AlarmStore()

    init() {
        NotificationManager.shared.configure()
        NotificationManager.shared.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                MainScreen()
            }
            .environmentObject(alarmStore)
            .preferredColorScheme(.dark)
        }
    }
}

struct MainScreen: View {
    @State private var showingWidgetHelp = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            let now = timeline.date
            let dayTime = MinecraftTime.dayTime(for: now)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Minecraft Clock")
                            .font(McFont.bold(22))
                            .foregroundStyle(Color.appText)
                        Text("Minecraft's clock item, on your home screen.")
                            .font(.system(size: 13))
                            .foregroundStyle(Color.appTextDim)
                    }

                    McCard {
                        Image(MinecraftTime.frameImageName(for: now))
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 220, height: 220)
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel(ClockUtilities.localTimeText(now, includeSeconds: false))
                    }

                    Text(ClockUtilities.localTimeText(now, includeSeconds: true))
                        .font(McFont.bold(32))
                        .foregroundStyle(Color.appText)
                        .frame(maxWidth: .infinity)

                    HStack(spacing: 8) {
                        NavigationLink(destination: AlarmsScreen()) {
                            Text("Alarms")
                        }
                        .buttonStyle(McButtonStyle())

                        NavigationLink(destination: TimerScreen()) {
                            Text("Timer")
                        }
                        .buttonStyle(McButtonStyle())

                        NavigationLink(destination: StopwatchScreen()) {
                            Text("Stopwatch")
                        }
                        .buttonStyle(McButtonStyle())
                    }

                    McCard {
                        VStack(spacing: 4) {
                            InfoRow(label: "Local time", value: ClockUtilities.localTimeText(now, includeSeconds: false))
                            InfoRow(label: "Minecraft time", value: MinecraftTime.worldClockText(dayTime))
                            InfoRow(label: "Minecraft day time", value: "\(Int(dayTime)) ticks")
                            InfoRow(label: "Dial frame", value: "\(MinecraftTime.clockFrame(dayTime)) / 63")
                            InfoRow(label: "Sky", value: MinecraftTime.phase(dayTime).rawValue)
                        }
                    }

                    Button("Add to home screen") {
                        showingWidgetHelp = true
                    }
                    .buttonStyle(McButtonStyle(primary: true))

                    Text("The dial is Minecraft's clock item: 64 frames, chosen from the world time with the same maths the game uses. Sunrise (tick 0) lines up with 06:00 on this device, so the sun sits at the top of the dial at noon and the moon at midnight.")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.appTextDim)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .background(Color.appBg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingWidgetHelp) {
                WidgetHelpView()
                    .presentationDetents([.medium])
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(Color.appTextSecondary)
            Spacer()
            Text(value)
                .font(McFont.body(12))
                .foregroundStyle(Color.appText)
        }
        .padding(.vertical, 4)
    }
}

struct WidgetHelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("iOS does not let apps pin widgets programmatically.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.appTextSecondary)
                Text("1. Long-press the Home Screen.\n2. Tap Edit → Add Widget.\n3. Search for Minecraft Clock.\n4. Choose a size and tap Add Widget.")
                    .font(McFont.body(13))
                    .foregroundStyle(Color.appText)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            .padding(24)
            .background(Color.appBg.ignoresSafeArea())
            .navigationTitle("Add widget")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
