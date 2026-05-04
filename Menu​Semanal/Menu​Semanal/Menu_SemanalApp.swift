import SwiftUI
import SwiftData

@main
struct Menu_SemanalApp: App {
    let container: ModelContainer

    init() {
        let schema = Schema([
            Dish.self,
            Ingredient.self,
            MenuTemplate.self,
            MenuSlot.self,
            WeekPlan.self,
            WeekPlanSlot.self,
            SavedShoppingList.self,
            SavedShoppingItem.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            print("Failed to open store: \(error). Recreating...")
            let url = config.url
            try? FileManager.default.removeItem(at: url)
            let walURL = url.deletingPathExtension().appendingPathExtension("store-wal")
            let shmURL = url.deletingPathExtension().appendingPathExtension("store-shm")
            try? FileManager.default.removeItem(at: walURL)
            try? FileManager.default.removeItem(at: shmURL)
            container = try! ModelContainer(for: schema, configurations: [config])
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
