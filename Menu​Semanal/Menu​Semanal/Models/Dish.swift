import Foundation
import SwiftData

@Model
final class Dish {
    var name: String
    var notes: String
    var categoryRawValue: String

    @Relationship(deleteRule: .cascade)
    var ingredients: [Ingredient]

    var menuSlots: [MenuSlot]
    var weekPlanSlots: [WeekPlanSlot]

    var dishCategory: DishCategory {
        get { DishCategory(rawValue: categoryRawValue) ?? .otro }
        set { categoryRawValue = newValue.rawValue }
    }

    init(name: String, notes: String = "", category: DishCategory = .otro, ingredients: [Ingredient] = []) {
        self.name = name
        self.notes = notes
        self.categoryRawValue = category.rawValue
        self.ingredients = ingredients
        self.menuSlots = []
        self.weekPlanSlots = []
    }
}
