import SwiftUI

struct TaskRowView: View {
    let task: Task
    let onEdit:   () -> Void
    let onToggle: () -> Void
    let onDelete: () -> Void

    @State private var pressing = false

    var body: some View {
        HStack(spacing: 14) {
            // Checkbox
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .fill(Color.neoSurface)
                        .frame(width: 28, height: 28)
                        .shadow(color: Color.neoLight, radius: 3, x: -2, y: -2)
                        .shadow(color: Color.neoDark,  radius: 3, x:  2, y:  2)

                    if task.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.neoAccent)
                    }
                }
            }

            // Priority stripe
            RoundedRectangle(cornerRadius: 2)
                .fill(task.priority.swiftUIColor)
                .frame(width: 3, height: 44)

            // Content
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(task.isCompleted ? Color.neoSecondary : Color.neoText)
                    .strikethrough(task.isCompleted, color: Color.neoSecondary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Image(systemName: task.priority.icon)
                        .font(.system(size: 11))
                        .foregroundStyle(task.priority.swiftUIColor)
                    Text(task.priority.rawValue)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.neoSecondary)

                    if let date = task.dueDate {
                        Text("·")
                            .foregroundStyle(Color.neoSecondary)
                        Image(systemName: "calendar")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.neoSecondary)
                        Text(date, style: .date)
                            .font(.system(size: 12))
                            .foregroundStyle(dueColor(date))
                    }

                    if task.calendarEventID != nil {
                        Image(systemName: "calendar.badge.checkmark")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.neoAccent)
                    }
                }
            }

            Spacer()

            // Edit button
            Button(action: onEdit) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.neoSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .neoRaised(cornerRadius: 18)
        .scaleEffect(pressing ? 0.97 : 1)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: pressing)
        .onLongPressGesture(minimumDuration: .infinity, pressing: { isPressing in
            pressing = isPressing
        }, perform: {})
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            Button(action: onEdit) {
                Label("Edit", systemImage: "pencil")
            }
            .tint(Color.neoAccent)
        }
    }

    private func dueColor(_ date: Date) -> Color {
        if Calendar.current.isDateInToday(date) { return .priorityMedium }
        if date < Date() { return .priorityHigh }
        return .neoSecondary
    }
}
