import SwiftUI
import SwiftData

@main
struct NeoTaskApp: App {
    @StateObject private var calendarService = CalendarService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: Task.self)
                .environmentObject(calendarService)
        }
    }
}
