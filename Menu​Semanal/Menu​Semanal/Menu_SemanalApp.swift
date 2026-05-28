import SwiftUI
import SwiftData

@main
struct Menu_SemanalApp: App {
    let container: ModelContainer

    init() {
        DatabaseBackup.backupBeforeOpen()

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
            fatalError("No se pudo abrir la base de datos: \(error). Los datos NO se han borrado. Hay un backup en: \(DatabaseBackup.backupPath)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    SeedData.populateIfEmpty(context: container.mainContext)
                }
        }
        .modelContainer(container)
    }
}
