import SwiftUI

struct StopwatchScreen: View {
    @State private var running = false
    @State private var elapsedMs: Int64 = 0
    @State private var startedAt = Date()
    @State private var now = Date()
    @State private var laps: [Int64] = []
    private let ticker = Timer.publish(every: 0.033, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Stopwatch")
                .font(McFont.bold(20))
                .foregroundStyle(Color.appText)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(formatStopwatch(currentElapsed))
                .font(McFont.bold(32))
                .foregroundStyle(Color.appText)
                .padding(.top, 16)

            HStack(spacing: 8) {
                Button(running ? "Stop" : "Start") {
                    if running {
                        elapsedMs += Int64(Date().timeIntervalSince(startedAt) * 1000)
                        running = false
                    } else {
                        startedAt = Date()
                        running = true
                    }
                }
                .buttonStyle(McButtonStyle(primary: true))

                Button("Lap") {
                    if running || elapsedMs > 0 {
                        laps.insert(currentElapsed, at: 0)
                    }
                }
                .buttonStyle(McButtonStyle())
                .disabled(!running && elapsedMs == 0)

                Button("Reset") {
                    running = false
                    elapsedMs = 0
                    laps.removeAll()
                }
                .buttonStyle(McButtonStyle())
            }

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(laps.enumerated()), id: \.offset) { index, lap in
                        HStack {
                            Text("Lap \(laps.count - index)")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.appTextDim)
                            Spacer()
                            Text(formatStopwatch(lap))
                                .font(McFont.body(13))
                                .foregroundStyle(Color.appText)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .toolbarBackground(Color.appBg, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onReceive(ticker) { date in
            if running { now = date }
        }
    }

    private var currentElapsed: Int64 {
        if running {
            return elapsedMs + Int64(now.timeIntervalSince(startedAt) * 1000)
        }
        return elapsedMs
    }
}

private func formatStopwatch(_ ms: Int64) -> String {
    let totalSeconds = Double(ms) / 1000.0
    let minutes = Int(totalSeconds / 60.0)
    let seconds = totalSeconds.truncatingRemainder(dividingBy: 60.0)
    return String(format: "%02d:%05.2f", minutes, seconds)
}
