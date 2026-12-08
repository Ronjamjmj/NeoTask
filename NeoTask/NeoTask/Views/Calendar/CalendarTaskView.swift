import SwiftUI
import SwiftData

struct CalendarTaskView: View {
    @Query private var tasks: [Task]
    @State private var selectedDate = Date()

    private var tasksForSelectedDate: [Task] {
        tasks.filter { task in
            guard let d = task.dueDate else { return false }
            return Calendar.current.isDate(d, inSameDayAs: selectedDate)
        }.sorted { ($0.priority.sortWeight) > ($1.priority.sortWeight) }
    }

    private var monthLabel: String {
        selectedDate.formatted(.dateTime.month(.wide).year())
    }

    var body: some View {
        ZStack {
            Color.neoBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                headerBar
                calendarGrid
                Divider()
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                taskListForDate
            }
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Calendar")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.neoText)
                Text(monthLabel)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.neoSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    // MARK: - Calendar grid
    private var calendarGrid: some View {
        VStack(spacing: 10) {
            weekdayHeader
            daysGrid
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .neoRaised(cornerRadius: 20)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private var weekdayHeader: some View {
        HStack {
            ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                Text(d)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.neoSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var daysGrid: some View {
        let days = generateDays()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
            ForEach(days, id: \.self) { date in
                if let date = date {
                    DayCell(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                        isToday:    Calendar.current.isDateInToday(date),
                        hasTasks:   hasTasks(on: date)
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDate = date
                        }
                    }
                } else {
                    Color.clear.frame(height: 36)
                }
            }
        }
    }

    // MARK: - Task list for selected date
    private var taskListForDate: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.neoText)
                .padding(.horizontal, 20)

            if tasksForSelectedDate.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "moon.zzz")
                        .font(.system(size: 32))
                        .foregroundStyle(Color.neoSecondary.opacity(0.4))
                    Text("No tasks this day")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.neoSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(tasksForSelectedDate) { task in
                            CalendarTaskRow(task: task)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
    }

    // MARK: - Helpers
    private func generateDays() -> [Date?] {
        let cal = Calendar.current
        guard let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: selectedDate)),
              let range = cal.range(of: .day, in: .month, for: monthStart) else { return [] }

        let firstWeekday = cal.component(.weekday, from: monthStart)
        let leadingBlanks = firstWeekday - 1

        var days: [Date?] = Array(repeating: nil, count: leadingBlanks)
        for day in range {
            days.append(cal.date(byAdding: .day, value: day - 1, to: monthStart))
        }
        return days
    }

    private func hasTasks(on date: Date) -> Bool {
        tasks.contains { task in
            guard let d = task.dueDate else { return false }
            return Calendar.current.isDate(d, inSameDayAs: date)
        }
    }
}

// MARK: - Day cell
struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasTasks: Bool
    let action: () -> Void

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                Text(dayNumber)
                    .font(.system(size: 14, weight: isToday || isSelected ? .bold : .regular))
                    .foregroundStyle(isSelected ? .white : (isToday ? Color.neoAccent : Color.neoText))
                    .frame(width: 36, height: 36)
                    .background(
                        Group {
                            if isSelected {
                                Circle().fill(Color.neoAccent)
                                    .shadow(color: Color.neoAccent.opacity(0.4), radius: 6, x: 0, y: 3)
                            } else if isToday {
                                Circle().stroke(Color.neoAccent, lineWidth: 1.5)
                            } else {
                                Circle().fill(Color.clear)
                            }
                        }
                    )

                if hasTasks {
                    Circle()
                        .fill(isSelected ? Color.white : Color.neoAccent)
                        .frame(width: 4, height: 4)
                        .offset(y: 2)
                }
            }
        }
    }
}

// MARK: - Calendar task row
struct CalendarTaskRow: View {
    let task: Task

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(task.priority.swiftUIColor)
                .frame(width: 3, height: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(task.isCompleted ? Color.neoSecondary : Color.neoText)
                    .strikethrough(task.isCompleted)
                Text(task.priority.rawValue)
                    .font(.system(size: 12))
                    .foregroundStyle(task.priority.swiftUIColor)
            }

            Spacer()

            if task.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.neoAccent)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .neoRaised(cornerRadius: 14)
    }
}

private extension Priority {
    var sortWeight: Int {
        switch self { case .high: return 3; case .medium: return 2; case .low: return 1 }
    }
}
