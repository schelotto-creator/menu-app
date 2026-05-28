import EventKit

struct RemindersList: Identifiable {
    let id: String
    let title: String
    let calendar: EKCalendar
}

struct RemindersExporter {

    static func requestAccess() async throws -> Bool {
        let store = EKEventStore()
        return try await store.requestFullAccessToReminders()
    }

    static func fetchLists() async throws -> [RemindersList] {
        let store = EKEventStore()
        let granted = try await store.requestFullAccessToReminders()
        guard granted else { throw RemindersError.accessDenied }

        return store.calendars(for: .reminder).map { cal in
            RemindersList(id: cal.calendarIdentifier, title: cal.title, calendar: cal)
        }.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    static func export(items: [SavedShoppingItem], to calendarID: String) async throws -> Int {
        let store = EKEventStore()
        let granted = try await store.requestFullAccessToReminders()
        guard granted else { throw RemindersError.accessDenied }

        guard let calendar = store.calendars(for: .reminder).first(where: { $0.calendarIdentifier == calendarID }) else {
            throw RemindersError.listNotFound
        }

        var count = 0
        for item in items {
            let reminder = EKReminder(eventStore: store)
            if item.isManual {
                reminder.title = item.name
            } else {
                reminder.title = "\(item.name) — \(formattedQuantity(item))"
            }
            reminder.calendar = calendar
            try store.save(reminder, commit: false)
            count += 1
        }

        try store.commit()
        return count
    }

    private static func formattedQuantity(_ item: SavedShoppingItem) -> String {
        let qty = item.totalQuantity
        if qty == qty.rounded() {
            return "\(Int(qty)) \(item.unit)"
        } else {
            return String(format: "%.1f %@", qty, item.unit)
        }
    }

    enum RemindersError: LocalizedError {
        case accessDenied
        case listNotFound

        var errorDescription: String? {
            switch self {
            case .accessDenied:
                return "No se ha concedido acceso a Recordatorios. Actívalo en Ajustes del Sistema > Privacidad."
            case .listNotFound:
                return "No se ha encontrado la lista de recordatorios seleccionada."
            }
        }
    }
}
