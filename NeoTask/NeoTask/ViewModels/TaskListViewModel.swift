import Foundation
import SwiftData
import Combine

@MainActor
final class TaskListViewModel: ObservableObject {
    @Published var filter: FilterOption = .all
    @Published var searchText: String = ""

    func filtered(_ tasks: [Task]) -> [Task] {
        let base: [Task]
        switch filter {
        case .all:
            base = tasks
        case .today:
            base = tasks.filter { task in
                guard let d = task.dueDate else { return false }
                return Calendar.current.isDateInToday(d)
            }
        case .upcoming:
            base = tasks.filter { task in
                guard let d = task.dueDate else { return false }
                return d > Date() && !Calendar.current.isDateInToday(d)
            }
        case .completed:
            base = tasks.filter { $0.isCompleted }
        case .high:
            base = tasks.filter { $0.priority == .high }
        case .medium:
            base = tasks.filter { $0.priority == .medium }
        case .low:
            base = tasks.filter { $0.priority == .low }
        }

        if searchText.isEmpty { return base }
        return base.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.notes.localizedCaseInsensitiveContains(searchText)
        }
    }

    func sortedAndFiltered(_ tasks: [Task]) -> [Task] {
        filtered(tasks).sorted {
            // Incomplete before complete, then by due date, then by priority weight
            if $0.isCompleted != $1.isCompleted { return !$0.isCompleted }
            let p0 = priorityWeight($0.priority)
            let p1 = priorityWeight($1.priority)
            if let d0 = $0.dueDate, let d1 = $1.dueDate { return d0 < d1 }
            if $0.dueDate != nil { return true }
            if $1.dueDate != nil { return false }
            return p0 > p1
        }
    }

    private func priorityWeight(_ p: Priority) -> Int {
        switch p { case .high: return 3; case .medium: return 2; case .low: return 1 }
    }
}
