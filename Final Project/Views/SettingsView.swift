import SwiftUI

struct SettingsView: View {
    @AppStorage("reminderEnabled") private var reminderEnabled = false
    @AppStorage("reminderHour") private var hour = 20
    @AppStorage("reminderMinute") private var minute = 0
    @State private var permissionDenied = false

    private var reminderTime: Binding<Date> {
        Binding(
            get: { Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? .now },
            set: { newValue in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                hour = parts.hour ?? 20
                minute = parts.minute ?? 0
                if reminderEnabled {
                    NotificationService.scheduleDailyReminder(hour: hour, minute: minute)
                }
            }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Daily reminder", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("Time", selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    Text("Get a nudge each day to log your habits.")
                }
            }
            .navigationTitle("Settings")
            .onChange(of: reminderEnabled) { _, enabled in
                Task {
                    if enabled {
                        if await NotificationService.requestAuthorization() {
                            NotificationService.scheduleDailyReminder(hour: hour, minute: minute)
                        } else {
                            reminderEnabled = false
                            permissionDenied = true
                        }
                    } else {
                        NotificationService.cancelDailyReminder()
                    }
                }
            }
            .alert("Notifications are turned off", isPresented: $permissionDenied) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Allow notifications for this app in the iOS Settings app to use reminders.")
            }
        }
    }
}
