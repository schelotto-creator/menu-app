import Foundation
import SwiftData

@Model
final class Ingredient {
    var name: String
    var quantity: Double
    var unit: String
    var categoryRawValue: String

    @Relationship(inverse: \Dish.ingredients)
    var dish: Dish?

    var category: IngredientCategory {
        get { IngredientCategory(rawValue: categoryRawValue) ?? .otros }
        set { categoryRawValue = newValue.rawValue }
    }

    init(name: String, quantity: Double = 0, unit: String = "g", category: IngredientCategory = .otros) {
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.categoryRawValue = category.rawValue
    }
}
