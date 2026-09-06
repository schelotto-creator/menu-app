import Foundation
import SwiftData

@Model
final class Dish {
    var name: String
    var notes: String
    var categoryRawValue: String

    /// Número de raciones para las que están calculadas las cantidades de `ingredients`.
    /// Es la base del escalado: si el plato es para 4 y comen 6, las cantidades se multiplican por 6/4.
    var servings: Int = 4

    @Relationship(deleteRule: .cascade)
    var ingredients: [Ingredient]

    var menuSlots: [MenuSlot]
    var weekPlanSlots: [WeekPlanSlot]

    var dishCategory: DishCategory {
        get { DishCategory(rawValue: categoryRawValue) ?? .otro }
        set { categoryRawValue = newValue.rawValue }
    }

    init(name: String, notes: String = "", category: DishCategory = .otro, servings: Int = 4, ingredients: [Ingredient] = []) {
        self.name = name
        self.notes = notes
        self.categoryRawValue = category.rawValue
        self.servings = max(1, servings)
        self.ingredients = ingredients
        self.menuSlots = []
        self.weekPlanSlots = []
    }
}
