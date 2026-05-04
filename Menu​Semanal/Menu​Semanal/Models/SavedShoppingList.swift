import Foundation
import SwiftData

@Model
final class SavedShoppingList {
    var createdAt: Date
    var planName: String

    @Relationship(deleteRule: .cascade)
    var items: [SavedShoppingItem]

    init(planName: String) {
        self.createdAt = Date()
        self.planName = planName
        self.items = []
    }
}
