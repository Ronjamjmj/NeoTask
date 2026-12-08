import SwiftUI
import SwiftData

struct TaskFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var calendarService: CalendarService

    let existingTask: Task?

    // Form state
    @State private var title      = ""
    @State private var notes      = ""
    @State private var priority   = Priority.medium
    @State private var hasDueDate = false
    @State private var dueDate    = Date()
    @State private var syncCal    = false

    @State private var calAccessDenied = false
    @State private var isSaving = false

    var isEditing: Bool { existingTask != nil }

    var body: some View {
        ZStack {
            Color.neoBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Handle bar
                Capsule()
                    .fill(Color.neoDark)
                    .frame(width: 36, height: 4)
                    .padding(.top, 10)
                    .padding(.bottom, 20)

                ScrollView {
                    VStack(spacing: 20) {
                        formHeader
                        titleField
                        notesField
                        priorityPicker
                        dueDateSection
                        calendarSection
                        saveButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear(perform: populateIfEditing)
        .alert("Calendar Access Denied", isPresented: $calAccessDenied) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please allow calendar access in Settings to sync tasks.")
        }
    }

    // MARK: - Sections

    private var formHeader: some View {
        HStack {
            Text(isEditing ? "Edit Task" : "New Task")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(Color.neoText)
            Spacer()
            if isEditing {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(Color.neoSecondary)
            }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Title", systemImage: "text.cursor")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.neoSecondary)
            TextField("What needs to be done?", text: $title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.neoText)
                .padding(14)
                .neoInset(cornerRadius: 14)
        }
    }

    private var notesField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Notes", systemImage: "note.text")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.neoSecondary)
            TextField("Add a note…", text: $notes, axis: .vertical)
                .font(.system(size: 15))
                .foregroundStyle(Color.neoText)
                .lineLimit(3...6)
                .padding(14)
                .neoInset(cornerRadius: 14)
        }
    }

    private var priorityPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Priority", systemImage: "flag.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.neoSecondary)
            HStack(spacing: 10) {
                ForEach(Priority.allCases, id: \.self) { p in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            priority = p
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: p.icon)
                            Text(p.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundStyle(priority == p ? .white : p.swiftUIColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(priority == p ? p.swiftUIColor : Color.neoSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .shadow(color: priority == p ? p.swiftUIColor.opacity(0.4) : Color.neoDark,
                                radius: priority == p ? 6 : 4, x: 2, y: 2)
                        .shadow(color: priority == p ? .clear : Color.neoLight,
                                radius: 4, x: -2, y: -2)
                    }
                }
            }
        }
    }

    private var dueDateSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Due Date", systemImage: "calendar")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.neoSecondary)

            HStack {
                Toggle("", isOn: $hasDueDate)
                    .labelsHidden()
                    .tint(Color.neoAccent)
                Text(hasDueDate ? "On" : "Off")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.neoSecondary)
                Spacer()
            }
            .padding(14)
            .neoRaised(cornerRadius: 14)

            if hasDueDate {
                DatePicker("", selection: $dueDate, in: Date()..., displayedComponents: [.date])
                    .datePickerStyle(.graphical)
                    .tint(Color.neoAccent)
                    .padding(14)
                    .neoRaised(cornerRadius: 18)
            }
        }
    }

    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Calendar Sync", systemImage: "calendar.badge.plus")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.neoSecondary)

            HStack {
                Toggle("", isOn: $syncCal)
                    .labelsHidden()
                    .tint(Color.neoAccent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Add to iOS Calendar")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.neoText)
                    Text("Creates an event on your device calendar")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.neoSecondary)
                }
                Spacer()
            }
            .padding(14)
            .neoRaised(cornerRadius: 14)
        }
    }

    private var saveButton: some View {
        Button {
            Swift.Task { await save() }
        } label: {
            HStack {
                if isSaving {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: isEditing ? "checkmark" : "plus")
                    Text(isEditing ? "Save Changes" : "Add Task")
                }
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(title.trimmingCharacters(in: .whitespaces).isEmpty
                        ? Color.neoSecondary
                        : Color.neoAccent)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.neoAccent.opacity(title.isEmpty ? 0 : 0.4), radius: 10, x: 0, y: 5)
        }
        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
    }

    // MARK: - Logic

    private func populateIfEditing() {
        guard let task = existingTask else { return }
        title      = task.title
        notes      = task.notes
        priority   = task.priority
        hasDueDate = task.dueDate != nil
        dueDate    = task.dueDate ?? Date()
        syncCal    = task.calendarEventID != nil
    }

    @MainActor
    private func save() async {
        isSaving = true
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { isSaving = false; return }

        if let task = existingTask {
            // Update
            if let oldID = task.calendarEventID {
                calendarService.removeEvent(identifier: oldID)
                task.calendarEventID = nil
            }
            task.title    = trimmedTitle
            task.notes    = notes
            task.priority = priority
            task.dueDate  = hasDueDate ? dueDate : nil

            if syncCal {
                let granted = await ensureCalendarAccess()
                if granted { task.calendarEventID = await calendarService.addEvent(for: task) }
            }
        } else {
            // Create
            let newTask = Task(
                title:    trimmedTitle,
                notes:    notes,
                priority: priority,
                dueDate:  hasDueDate ? dueDate : nil
            )
            modelContext.insert(newTask)

            if syncCal {
                let granted = await ensureCalendarAccess()
                if granted { newTask.calendarEventID = await calendarService.addEvent(for: newTask) }
            }
        }

        isSaving = false
        dismiss()
    }

    private func ensureCalendarAccess() async -> Bool {
        switch calendarService.authorizationStatus {
        case .fullAccess:
            return true
        case .notDetermined:
            return await calendarService.requestAccess()
        default:
            calAccessDenied = true
            return false
        }
    }
}
