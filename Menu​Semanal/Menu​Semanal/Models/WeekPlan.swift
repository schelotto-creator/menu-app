import Foundation
import SwiftData

@Model
final class WeekPlan {
    var name: String
    var weekStartDate: Date
    var isConfirmed: Bool
    var createdAt: Date

    /// Comensales habituales de la semana. Cada comida puede tener su propia excepción
    /// en `WeekPlanSlot.dinersOverride`.
    var diners: Int = 4

    @Relationship(deleteRule: .cascade)
    var slots: [WeekPlanSlot]

    init(name: String, weekStartDate: Date, isConfirmed: Bool = false, diners: Int = 4, slots: [WeekPlanSlot] = []) {
        self.name = name
        self.weekStartDate = weekStartDate
        self.isConfirmed = isConfirmed
        self.createdAt = Date()
        self.diners = max(1, diners)
        self.slots = slots
    }
}
