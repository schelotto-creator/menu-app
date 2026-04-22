import Foundation
import SwiftData

@Model
final class MenuSlot {
    var dayRawValue: Int
    var mealRawValue: Int

    @Relationship
    var dish: Dish?

    @Relationship(inverse: \MenuTemplate.slots)
    var template: MenuTemplate?

    var day: DayOfWeek {
        get { DayOfWeek(rawValue: dayRawValue) ?? .lunes }
        set { dayRawValue = newValue.rawValue }
    }

    var meal: MealType {
        get { MealType(rawValue: mealRawValue) ?? .desayuno }
        set { mealRawValue = newValue.rawValue }
    }

    init(day: DayOfWeek, meal: MealType, dish: Dish? = nil) {
        self.dayRawValue = day.rawValue
        self.mealRawValue = meal.rawValue
        self.dish = dish
    }
}
