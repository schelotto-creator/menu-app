import Foundation
import SwiftData

@Model
final class Dish {
    var name: String
    var notes: String

    @Relationship(deleteRule: .cascade)
    var ingredients: [Ingredient]

    var menuSlots: [MenuSlot]
    var weekPlanSlots: [WeekPlanSlot]

    init(name: String, notes: String = "", ingredients: [Ingredient] = []) {
        self.name = name
        self.notes = notes
        self.ingredients = ingredients
        self.menuSlots = []
        self.weekPlanSlots = []
    }
}
