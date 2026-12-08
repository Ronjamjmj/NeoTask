import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.neoBackground.ignoresSafeArea()

            TabView(selection: $selectedTab) {
                TaskListView()
                    .tag(0)
                CalendarTaskView()
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            NeoTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
        }
    }
}

// MARK: - Custom tab bar
struct NeoTabBar: View {
    @Binding var selectedTab: Int

    private let items: [(icon: String, label: String)] = [
        ("checklist", "Tasks"),
        ("calendar", "Calendar")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { idx in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = idx
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: items[idx].icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(items[idx].label)
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundStyle(selectedTab == idx ? Color.neoAccent : Color.neoSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
            }
        }
        .neoRaised(cornerRadius: 24)
    }
}
