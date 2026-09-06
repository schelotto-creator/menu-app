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

    /// Ingrediente acumulado de todo el plan, ya escalado al número de comensales de cada comida.
    private struct Aggregated {
        var totalQuantity: Double
        var category: IngredientCategory
        var displayName: String
        var dishes: Set<String>
    }

    private struct GroupKey: Hashable {
        let name: String
        let unit: String
    }

    /// Recorre el plan sumando ingredientes. Cada comida se escala por sus propios comensales
    /// (`slot.scaleFactor`), y el redondeo se aplica al final sobre el total, no plato a plato.
    private static func aggregate(from plan: WeekPlan) -> [GroupKey: Aggregated] {
        var grouped: [GroupKey: Aggregated] = [:]

        for slot in plan.slots {
            guard let dish = slot.dish else { continue }
            let factor = slot.scaleFactor

            for ingredient in dish.ingredients {
                let key = GroupKey(
                    name: ingredient.name.lowercased().trimmingCharacters(in: .whitespaces),
                    unit: ingredient.unit.lowercased().trimmingCharacters(in: .whitespaces)
                )
                let quantity = PortionScaler.scaled(ingredient.quantity, factor: factor)
                let label = dishLabel(for: dish, slot: slot)

                if var existing = grouped[key] {
                    existing.totalQuantity += quantity
                    existing.dishes.insert(label)
                    grouped[key] = existing
                } else {
                    grouped[key] = Aggregated(
                        totalQuantity: quantity,
                        category: ingredient.category,
                        displayName: ingredient.name,
                        dishes: [label]
                    )
                }
            }
        }

        return grouped
    }

    /// "Lentejas estofadas" o, si la comida no va para las raciones base, "Lentejas estofadas (6 com.)".
    private static func dishLabel(for dish: Dish, slot: WeekPlanSlot) -> String {
        guard abs(slot.scaleFactor - 1) > 0.001 else { return dish.name }
        return "\(dish.name) (\(slot.diners) com.)"
    }

    static func generate(from plan: WeekPlan) -> [ShoppingSection] {
        let grouped = aggregate(from: plan)

        let items = grouped.map { key, value in
            ShoppingItem(
                name: value.displayName,
                totalQuantity: PortionScaler.rounded(value.totalQuantity, unit: key.unit),
                unit: key.unit,
                category: value.category
            )
        }

        let byCategory = Dictionary(grouping: items) { $0.category }

        return IngredientCategory.allCases.compactMap { category -> ShoppingSection? in
            guard let categoryItems = byCategory[category], !categoryItems.isEmpty else {
                return nil
            }
            return ShoppingSection(
                category: category,
                items: categoryItems.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            )
        }
    }

    static func createSavedList(from plan: WeekPlan) -> SavedShoppingList {
        let grouped = aggregate(from: plan)

        let savedList = SavedShoppingList(planName: plan.name)
        let byCategory = Dictionary(grouping: grouped) { $0.value.category }

        var order = 0
        for category in IngredientCategory.allCases {
            guard let items = byCategory[category] else { continue }
            let sorted = items.sorted { $0.value.displayName.localizedCaseInsensitiveCompare($1.value.displayName) == .orderedAscending }
            for (key, value) in sorted {
                let saved = SavedShoppingItem(
                    name: value.displayName,
                    totalQuantity: PortionScaler.rounded(value.totalQuantity, unit: key.unit),
                    unit: key.unit,
                    category: value.category,
                    order: order,
                    dishNames: value.dishes.sorted().joined(separator: ", ")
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
