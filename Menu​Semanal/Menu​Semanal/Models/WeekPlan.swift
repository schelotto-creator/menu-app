import Foundation
import SwiftData

@Model
final class WeekPlan {
    var name: String
    var weekStartDate: Date
    var isConfirmed: Bool
    var createdAt: Date

    @Relationship(deleteRule: .cascade)
    var slots: [WeekPlanSlot]

    init(name: String, weekStartDate: Date, isConfirmed: Bool = false, slots: [WeekPlanSlot] = []) {
        self.name = name
        self.weekStartDate = weekStartDate
        self.isConfirmed = isConfirmed
        self.createdAt = Date()
        self.slots = slots
    }
}
