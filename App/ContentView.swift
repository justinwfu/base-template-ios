import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
    }
}

private struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Item.createdAt, order: .reverse) private var items: [Item]

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    ContentUnavailableView(
                        "No items yet",
                        systemImage: "tray",
                        description: Text("Tap + to add the first one.")
                    )
                } else {
                    ForEach(items) { item in
                        Text(item.title)
                    }
                    .onDelete(perform: delete)
                }
            }
            .navigationTitle("__PROJECT_PASCAL__")
            .toolbar {
                Button {
                    add()
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }

    private func add() {
        let item = Item(title: "New item")
        context.insert(item)
        Analytics.shared.capture("item_added")
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            context.delete(items[index])
        }
        Analytics.shared.capture("item_deleted", properties: ["count": offsets.count])
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Item.self], inMemory: true)
}
