import Foundation
import SwiftData

enum Priority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var color: String {
        switch self {
        case .low:    return "PriorityLow"
        case .medium: return "PriorityMedium"
        case .high:   return "PriorityHigh"
        }
    }

    var icon: String {
        switch self {
        case .low:    return "arrow.down.circle.fill"
        case .medium: return "minus.circle.fill"
        case .high:   return "arrow.up.circle.fill"
        }
    }
}

@Model
final class Task {
    var id: UUID
    var title: String
    var notes: String
    var priority: Priority
    var dueDate: Date?
    var isCompleted: Bool
    var calendarEventID: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        priority: Priority = .medium,
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        calendarEventID: String? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.priority = priority
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.calendarEventID = calendarEventID
        self.createdAt = Date()
    }
}
