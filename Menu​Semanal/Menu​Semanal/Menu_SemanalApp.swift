import SwiftUI
import SwiftData

@main
struct Menu_SemanalApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            Dish.self,
            Ingredient.self,
            MenuTemplate.self,
            MenuSlot.self,
            WeekPlan.self,
            WeekPlanSlot.self
        ])
    }
}
