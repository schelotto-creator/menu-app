import Foundation

struct ShoppingItem: Identifiable {
    var id: String { "\(name.lowercased())_\(unit.lowercased())" }
    let name: String
    let totalQuantity: Double
    let unit: String
    let category: IngredientCategory
}

struct ShoppingSection: Identifiable {
    var id: String { category.rawValue }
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

    static func createSavedList(from plan: WeekPlan) -> SavedShoppingList {
        let sections = generate(from: plan)
        let savedList = SavedShoppingList(planName: plan.name)
        var order = 0
        for section in sections {
            for item in section.items {
                let saved = SavedShoppingItem(
                    name: item.name,
                    totalQuantity: item.totalQuantity,
                    unit: item.unit,
                    category: item.category,
                    order: order
                )
                savedList.items.append(saved)
                order += 1
            }
        }
        return savedList
    }

    static func formatAsText(sections: [ShoppingSection]) -> String {
        var lines: [String] = ["Lista de compra", ""]
        for section in sections {
            lines.append("▸ \(section.category.rawValue)")
            for item in section.items {
                let qty = item.totalQuantity == item.totalQuantity.rounded()
                    ? "\(Int(item.totalQuantity))"
                    : String(format: "%.1f", item.totalQuantity)
                lines.append("  ☐ \(item.name) — \(qty) \(item.unit)")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }
}
