import Foundation
import SwiftData

@Model
final class MenuTemplate {
    var name: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade)
    var slots: [MenuSlot]

    init(name: String, slots: [MenuSlot] = []) {
        self.name = name
        self.createdAt = Date()
        self.slots = slots
    }
}
