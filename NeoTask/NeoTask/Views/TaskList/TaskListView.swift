import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Task.createdAt, order: .reverse) private var tasks: [Task]

    @StateObject private var vm = TaskListViewModel()
    @EnvironmentObject  private var calendarService: CalendarService

    @State private var showAddTask   = false
    @State private var editingTask: Task?
    @State private var showPDFPreview = false

    var body: some View {
        ZStack {
            Color.neoBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                searchBar
                filterBar
                taskList
            }
        }
        .sheet(isPresented: $showAddTask) {
            TaskFormView(existingTask: nil)
                .environmentObject(calendarService)
        }
        .sheet(item: $editingTask) { task in
            TaskFormView(existingTask: task)
                .environmentObject(calendarService)
        }
        .sheet(isPresented: $showPDFPreview) {
            PDFPreviewView(tasks: vm.sortedAndFiltered(tasks))
        }
    }

    // MARK: - Header
    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("NeoTask")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.neoText)
                Text("\(vm.sortedAndFiltered(tasks).filter { !$0.isCompleted }.count) remaining")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.neoSecondary)
            }
            Spacer()
            HStack(spacing: 12) {
                Button { showPDFPreview = true } label: {
                    Image(systemName: "arrow.down.doc.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.neoAccent)
                        .frame(width: 44, height: 44)
                        .neoRaised(cornerRadius: 14)
                }
                Button { showAddTask = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.neoAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: Color.neoAccent.opacity(0.4), radius: 8, x: 0, y: 4)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    // MARK: - Search
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.neoSecondary)
            TextField("Search tasks…", text: $vm.searchText)
                .foregroundStyle(Color.neoText)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .neoInset(cornerRadius: 14)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }

    // MARK: - Filter chips
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(FilterOption.allCases, id: \.self) { option in
                    FilterChip(option: option, isSelected: vm.filter == option) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            vm.filter = option
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 12)
    }

    // MARK: - Task list
    private var taskList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                let displayed = vm.sortedAndFiltered(tasks)
                if displayed.isEmpty {
                    emptyState
                } else {
                    ForEach(displayed) { task in
                        TaskRowView(task: task) {
                            editingTask = task
                        } onToggle: {
                            withAnimation { task.isCompleted.toggle() }
                        } onDelete: {
                            deleteTask(task)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 100) // clear of tab bar
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundStyle(Color.neoSecondary.opacity(0.5))
            Text("No tasks here")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.neoSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    // MARK: - Helpers
    private func deleteTask(_ task: Task) {
        if let id = task.calendarEventID {
            calendarService.removeEvent(identifier: id)
        }
        modelContext.delete(task)
    }
}

// MARK: - Filter chip
struct FilterChip: View {
    let option: FilterOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(option.rawValue)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? .white : Color.neoSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.neoAccent : Color.neoSurface)
                .clipShape(Capsule())
                .shadow(color: isSelected ? Color.neoAccent.opacity(0.35) : Color.neoDark,
                        radius: isSelected ? 6 : 4, x: 2, y: 2)
                .shadow(color: isSelected ? .clear : Color.neoLight,
                        radius: 4, x: -2, y: -2)
        }
    }
}
