import Foundation
import SwiftData

@Model
final class WeekPlanSlot {
    var dayRawValue: Int
    var mealRawValue: Int

    /// Comensales solo para esta comida. `nil` = se usan los del plan.
    var dinersOverride: Int?

    @Relationship
    var dish: Dish?

    @Relationship(inverse: \WeekPlan.slots)
    var weekPlan: WeekPlan?

    var day: DayOfWeek {
        get { DayOfWeek(rawValue: dayRawValue) ?? .lunes }
        set { dayRawValue = newValue.rawValue }
    }

    var meal: MealType {
        get { MealType(rawValue: mealRawValue) ?? .desayuno }
        set { mealRawValue = newValue.rawValue }
    }

    /// Comensales que realmente cuentan para esta comida.
    var diners: Int {
        dinersOverride ?? weekPlan?.diners ?? 4
    }

    /// Factor por el que hay que multiplicar las cantidades del plato.
    var scaleFactor: Double {
        guard let dish, dish.servings > 0 else { return 1 }
        return Double(diners) / Double(dish.servings)
    }

    init(day: DayOfWeek, meal: MealType, dish: Dish? = nil, dinersOverride: Int? = nil) {
        self.dayRawValue = day.rawValue
        self.mealRawValue = meal.rawValue
        self.dish = dish
        self.dinersOverride = dinersOverride
    }
}
