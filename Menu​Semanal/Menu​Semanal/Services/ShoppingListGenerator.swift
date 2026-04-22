import Foundation

struct ShoppingItem: Identifiable {
    let id = UUID()
    let name: String
    let totalQuantity: Double
    let unit: String
    let category: IngredientCategory
}

struct ShoppingSection: Identifiable {
    let id = UUID()
    let category: IngredientCategory
    let items: [ShoppingItem]
}

struct ShoppingListGenerator {

    static func generate(from plan: WeekPlan) -> [ShoppingSection] {
        // 1. Collect all ingredients from all slots
        var allIngredients: [Ingredient] = []
        for slot in plan.slots {
            guard let dish = slot.dish else { continue }
            allIngredients.append(contentsOf: dish.ingredients)
        }

        // 2. Group by (normalizedName, unit) and sum quantities
        struct GroupKey: Hashable {
            let name: String
            let unit: String
        }

        var grouped: [GroupKey: (totalQuantity: Double, category: IngredientCategory, displayName: String)] = [:]

        for ingredient in allIngredients {
            let key = GroupKey(
                name: ingredient.name.lowercased().trimmingCharacters(in: .whitespaces),
                unit: ingredient.unit.lowercased().trimmingCharacters(in: .whitespaces)
            )
            if var existing = grouped[key] {
                existing.totalQuantity += ingredient.quantity
                grouped[key] = existing
            } else {
                grouped[key] = (
                    totalQuantity: ingredient.quantity,
                    category: ingredient.category,
                    displayName: ingredient.name
                )
            }
        }

        // 3. Convert to ShoppingItems
        let items = grouped.map { (key, value) in
            ShoppingItem(
                name: value.displayName,
                totalQuantity: value.totalQuantity,
                unit: key.unit,
                category: value.category
            )
        }

        // 4. Group by category and sort
        let byCategory = Dictionary(grouping: items) { $0.category }

        let sections = IngredientCategory.allCases.compactMap { category -> ShoppingSection? in
            guard let categoryItems = byCategory[category], !categoryItems.isEmpty else {
                return nil
            }
            return ShoppingSection(
                category: category,
                items: categoryItems.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            )
        }

        return sections
    }
}
