import Foundation
import EventKit

@MainActor
final class CalendarService: ObservableObject {
    private let store = EKEventStore()

    @Published var authorizationStatus: EKAuthorizationStatus = .notDetermined

    init() {
        authorizationStatus = EKEventStore.authorizationStatus(for: .event)
    }

    func requestAccess() async -> Bool {
        do {
            let granted = try await store.requestFullAccessToEvents()
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
            return granted
        } catch {
            return false
        }
    }

    /// Adds a task to the device calendar. Returns the event identifier on success.
    func addEvent(for task: Task) async -> String? {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return nil }
        let event = EKEvent(eventStore: store)
        event.title = task.title
        event.notes = task.notes.isEmpty ? nil : task.notes
        let date = task.dueDate ?? Date()
        event.startDate = Calendar.current.startOfDay(for: date)
        event.endDate   = Calendar.current.date(byAdding: .hour, value: 1, to: event.startDate)!
        event.isAllDay  = task.dueDate == nil
        event.calendar  = store.defaultCalendarForNewEvents
        do {
            try store.save(event, span: .thisEvent)
            return event.eventIdentifier
        } catch {
            return nil
        }
    }

    /// Removes a previously created calendar event.
    func removeEvent(identifier: String) {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { return }
        if let event = store.event(withIdentifier: identifier) {
            try? store.remove(event, span: .thisEvent)
        }
    }
}
