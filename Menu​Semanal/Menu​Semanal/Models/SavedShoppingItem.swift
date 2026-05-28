import Foundation
import SwiftData

@Model
final class SavedShoppingItem {
    var name: String
    var totalQuantity: Double
    var unit: String
    var categoryRawValue: String
    var isChecked: Bool
    var isManual: Bool
    var order: Int
    var dishNames: String

    @Relationship(inverse: \SavedShoppingList.items)
    var shoppingList: SavedShoppingList?

    var category: IngredientCategory {
        get { IngredientCategory(rawValue: categoryRawValue) ?? .otros }
        set { categoryRawValue = newValue.rawValue }
    }

    init(name: String, totalQuantity: Double, unit: String, category: IngredientCategory, isManual: Bool = false, order: Int = 0, dishNames: String = "") {
        self.name = name
        self.totalQuantity = totalQuantity
        self.unit = unit
        self.categoryRawValue = category.rawValue
        self.isChecked = false
        self.isManual = isManual
        self.order = order
        self.dishNames = dishNames
    }
}
