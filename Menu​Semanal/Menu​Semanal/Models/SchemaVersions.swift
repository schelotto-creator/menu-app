import Foundation
import SwiftData

enum SchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            Dish.self,
            Ingredient.self,
            MenuTemplate.self,
            MenuSlot.self,
            WeekPlan.self,
            WeekPlanSlot.self,
            SavedShoppingList.self,
            SavedShoppingItem.self
        ]
    }
}

enum MenuSemanalMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
