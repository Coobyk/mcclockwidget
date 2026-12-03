import SwiftUI

struct AlarmsScreen: View {
    @EnvironmentObject private var store: AlarmStore
    @State private var editing: AlarmEditorContext?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Alarms")
                .font(McFont.bold(20))
                .foregroundStyle(Color.appText)
            Text("iOS delivers alarms as local notifications. Keep notifications enabled for Minecraft Clock.")
                .font(.system(size: 11))
                .foregroundStyle(Color.appTextDim)

            ScrollView {
                LazyVStack(spacing: 10) {
                    if store.alarms.isEmpty {
                        Text("No alarms yet. Tap \"Add alarm\".")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.appTextDim)
                            .padding(.vertical, 16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    ForEach(store.alarms.sorted { $0.hour * 60 + $0.minute < $1.hour * 60 + $1.minute }) { alarm in
                        AlarmRow(
                            alarm: alarm,
                            toggle: { enabled in
                                var copy = alarm
                                copy.enabled = enabled
                                if enabled && copy.isSpentOneTime { copy.createdAt = Date() }
                                store.save(copy)
                                if enabled { NotificationManager.shared.schedule(alarm: copy) } else { NotificationManager.shared.cancel(alarm: copy) }
                            },
                            delete: {
                                NotificationManager.shared.cancel(alarm: alarm)
                                store.delete(alarm)
                            },
                            open: {
                                editing = AlarmEditorContext(alarm: alarm, isNew: false)
                            }
                        )
                    }
                }
            }

            Button("Add alarm") {
                editing = AlarmEditorContext(alarm: AlarmModel(), isNew: true)
            }
            .buttonStyle(McButtonStyle(primary: true))
        }
        .padding(20)
        .background(Color.appBg.ignoresSafeArea())
        .navigationTitle("")
        .toolbarBackground(Color.appBg, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(item: $editing) { context in
            AlarmEditSheet(alarm: context.alarm, isNew: context.isNew) { saved in
                store.save(saved)
                if saved.enabled { NotificationManager.shared.schedule(alarm: saved) }
                editing = nil
            } cancel: {
                editing = nil
            }
        }
    }
}


struct AlarmEditorContext: Identifiable {
    let alarm: AlarmModel
    let isNew: Bool

    var id: Int64 { alarm.id }
}

struct AlarmRow: View {
    let alarm: AlarmModel
    let toggle: (Bool) -> Void
    let delete: () -> Void
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(alarm.timeText)
                        .font(McFont.bold(20))
                        .foregroundStyle(Color.appText)
                    Text((alarm.label.isEmpty ? "" : alarm.label + "  ·  ") + alarm.daysText)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.appTextDim)
                }
                Spacer()
                Toggle("", isOn: Binding(get: { alarm.enabled }, set: toggle))
                    .labelsHidden()
                    .tint(Color.mcGreen)
                    .onTapGesture {}
                Button("✕", action: delete)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appText)
            }
            .padding(16)
            .background(Color.appSurface)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.appBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

struct AlarmEditSheet: View {
    let original: AlarmModel
    let isNew: Bool
    let save: (AlarmModel) -> Void
    let cancel: () -> Void

    @State private var time: Date
    @State private var label: String
    @State private var enabledDays: [Bool]

    init(alarm: AlarmModel, isNew: Bool, save: @escaping (AlarmModel) -> Void, cancel: @escaping () -> Void) {
        self.original = alarm
        self.isNew = isNew
        self.save = save
        self.cancel = cancel
        var components = DateComponents()
        components.hour = alarm.hour
        components.minute = alarm.minute
        components.second = 0
        _time = State(initialValue: Calendar.current.date(from: components) ?? Date())
        _label = State(initialValue: alarm.label)
        _enabledDays = State(initialValue: (0..<7).map { (alarm.days & (1 << $0)) != 0 })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .colorScheme(.dark)
                        .frame(maxWidth: .infinity)

                    TextField("Label (optional)", text: $label)
                        .font(.system(size: 15))
                        .foregroundStyle(Color.appText)
                        .padding(12)
                        .background(Color.appSurfaceLight)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Text("Repeat")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.appTextSecondary)

                    HStack(spacing: 6) {
                        ForEach(0..<7, id: \.self) { index in
                            Button(dayName(index)) {
                                enabledDays[index].toggle()
                            }
                            .font(McFont.body(10))
                            .foregroundStyle(enabledDays[index] ? Color.appBg : Color.appTextDim)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(enabledDays[index] ? Color.mcGreen : Color.appSurfaceLight)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }

                    Text("Leave all unselected for a one-time alarm.")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.appTextDim)
                }
                .padding(20)
            }
            .background(Color.appBg.ignoresSafeArea())
            .navigationTitle(isNew ? "New alarm" : "Edit alarm")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", action: cancel)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        var alarm = original
                        let components = Calendar.current.dateComponents([.hour, .minute], from: time)
                        let newHour = components.hour ?? alarm.hour
                        let newMinute = components.minute ?? alarm.minute
                        let newDays = enabledDays.enumerated().reduce(0) { $1.element ? $0 | (1 << $1.offset) : $0 }
                        if isNew || newHour != original.hour || newMinute != original.minute || newDays != original.days {
                            alarm.createdAt = Date()
                        }
                        alarm.hour = newHour
                        alarm.minute = newMinute
                        alarm.label = label.trimmingCharacters(in: .whitespacesAndNewlines)
                        alarm.days = newDays
                        save(alarm)
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }

    private func dayName(_ index: Int) -> String {
        ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"][index]
    }
}
