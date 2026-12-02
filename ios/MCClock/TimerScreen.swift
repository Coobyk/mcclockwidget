import SwiftUI

struct TimerScreen: View {
    @State private var remainingMs: Int64 = TimerStorage.remainingMilliseconds
    @State private var running = TimerStorage.running
    @State private var hasActive = TimerStorage.endAt != nil
    @State private var hours = "0"
    @State private var minutes = "5"
    @State private var seconds = "0"
    private let ticker = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Timer")
                .font(McFont.bold(20))
                .foregroundStyle(Color.appText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(formatMilliseconds(remainingMs))
                .font(McFont.bold(34))
                .foregroundStyle(Color.appText)
                .padding(.top, 16)

            if !running && !hasActive {
                HStack(spacing: 8) {
                    TimerField(value: $hours, hint: "h")
                    TimerField(value: $minutes, hint: "m")
                    TimerField(value: $seconds, hint: "s")
                }
            }

            HStack(spacing: 8) {
                Button(startTitle) {
                    startOrResume()
                }
                .buttonStyle(McButtonStyle(primary: true))
                .disabled(running)

                Button("Pause") {
                    pause()
                }
                .buttonStyle(McButtonStyle())
                .disabled(!running)

                Button("Reset") {
                    reset()
                }
                .buttonStyle(McButtonStyle())
            }

            Spacer()
        }
        .padding(24)
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .toolbarBackground(Color.appBg, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onReceive(ticker) { _ in refresh() }
        .onAppear(perform: refresh)
    }

    private var startTitle: String {
        if running { return "Running" }
        return remainingMs > 0 && hasActive ? "Resume" : "Start"
    }

    private func refresh() {
        if running, let endAt = TimerStorage.endAt {
            remainingMs = max(0, Int64(endAt.timeIntervalSinceNow * 1000))
            if remainingMs == 0 {
                running = false
                hasActive = false
                TimerStorage.reset()
                NotificationManager.shared.cancelTimer()
            }
        }
    }

    private func startOrResume() {
        guard !running else { return }
        if remainingMs > 0 && hasActive {
            TimerStorage.endAt = Date().addingTimeInterval(Double(remainingMs) / 1000.0)
        } else {
            let ms = Int64(timerNumber(hours) * 3_600_000 + timerNumber(minutes) * 60_000 + timerNumber(seconds) * 1000)
            guard ms > 0 else { return }
            remainingMs = ms
            TimerStorage.remainingMilliseconds = ms
            TimerStorage.endAt = Date().addingTimeInterval(Double(ms) / 1000.0)
        }
        TimerStorage.running = true
        running = true
        hasActive = true
        if let endAt = TimerStorage.endAt {
            NotificationManager.shared.scheduleTimer(endAt: endAt)
        }
    }

    private func pause() {
        guard running else { return }
        refresh()
        TimerStorage.remainingMilliseconds = remainingMs
        TimerStorage.running = false
        running = false
        NotificationManager.shared.cancelTimer()
    }

    private func reset() {
        TimerStorage.reset()
        NotificationManager.shared.cancelTimer()
        remainingMs = 0
        running = false
        hasActive = false
        hours = "0"
        minutes = "5"
        seconds = "0"
    }
}

struct TimerField: View {
    @Binding var value: String
    let hint: String

    var body: some View {
        TextField(hint, text: Binding(get: { value }, set: { value = String($0.filter(\.isNumber).prefix(2)) }))
            .keyboardType(.numberPad)
            .font(McFont.body(15))
            .foregroundStyle(Color.appText)
            .multilineTextAlignment(.center)
            .padding(12)
            .background(Color.appSurface)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.appTextDim, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private func timerNumber(_ value: String) -> Int {
    NumberFormatter().number(from: value)?.intValue ?? Int(value) ?? 0
}

private func formatMilliseconds(_ ms: Int64) -> String {
    let totalSeconds = Int(ms / 1000)
    return String(format: "%02d:%02d:%02d", totalSeconds / 3600, (totalSeconds % 3600) / 60, totalSeconds % 60)
}
