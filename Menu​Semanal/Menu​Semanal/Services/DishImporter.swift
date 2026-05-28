import Foundation
import SwiftData

struct DishImporter {

    struct ImportResult {
        let created: Int
        let overwritten: Int
        let skipped: Int
    }

    struct ParsedIngredient {
        let name: String
        let quantity: Double
        let unit: String
        let category: IngredientCategory
    }

    struct ParsedDish {
        let name: String
        let category: DishCategory
        let ingredients: [ParsedIngredient]
    }

    enum ConflictResolution {
        case overwrite
        case duplicate
        case skip
    }

    static func parseFile(url: URL) throws -> [ParsedDish] {
        guard url.startAccessingSecurityScopedResource() else {
            throw ImportError.accessDenied
        }
        defer { url.stopAccessingSecurityScopedResource() }

        let rows: [[String]]
        if url.pathExtension.lowercased() == "xlsx" {
            rows = try XLSXReader.readRows(from: url)
        } else {
            let data = try Data(contentsOf: url)
            guard let content = String(data: data, encoding: .utf8)
                    ?? String(data: data, encoding: .isoLatin1) else {
                throw ImportError.invalidEncoding
            }
            let lines = content.components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            let separator = detectSeparator(lines.first ?? "")
            rows = lines.map { parseCSVLine($0, separator: separator) }
        }

        return parseRows(rows)
    }

    static func conflictCount(_ dishes: [ParsedDish], context: ModelContext) -> Int {
        let existingNames = fetchExistingDishNames(context: context)
        return dishes.filter { existingNames.contains($0.name.lowercased()) }.count
    }

    @MainActor
    static func insertParsedDishes(_ dishes: [ParsedDish], resolution: ConflictResolution, context: ModelContext) -> ImportResult {
        let existingDishes = fetchExistingDishes(context: context)

        var created = 0
        var overwritten = 0
        var skipped = 0

        for parsed in dishes {
            if let existing = existingDishes[parsed.name.lowercased()] {
                switch resolution {
                case .skip:
                    skipped += 1
                case .duplicate:
                    insertNewDish(parsed, context: context)
                    created += 1
                case .overwrite:
                    overwriteDish(existing, with: parsed, context: context)
                    overwritten += 1
                }
            } else {
                insertNewDish(parsed, context: context)
                created += 1
            }
        }

        try? context.save()
        return ImportResult(created: created, overwritten: overwritten, skipped: skipped)
    }

    private static func insertNewDish(_ parsed: ParsedDish, context: ModelContext) {
        let dish = Dish(name: parsed.name, category: parsed.category)
        for ing in parsed.ingredients {
            dish.ingredients.append(Ingredient(name: ing.name, quantity: ing.quantity, unit: ing.unit, category: ing.category))
        }
        context.insert(dish)
    }

    private static func overwriteDish(_ existing: Dish, with parsed: ParsedDish, context: ModelContext) {
        existing.dishCategory = parsed.category
        for ingredient in existing.ingredients {
            context.delete(ingredient)
        }
        existing.ingredients = []
        for ing in parsed.ingredients {
            existing.ingredients.append(Ingredient(name: ing.name, quantity: ing.quantity, unit: ing.unit, category: ing.category))
        }
    }

    private static func fetchExistingDishes(context: ModelContext) -> [String: Dish] {
        let descriptor = FetchDescriptor<Dish>()
        let dishes = (try? context.fetch(descriptor)) ?? []
        var map: [String: Dish] = [:]
        for dish in dishes {
            map[dish.name.lowercased()] = dish
        }
        return map
    }

    // MARK: - Parsing

    private static func parseRows(_ rows: [[String]]) -> [ParsedDish] {
        guard !rows.isEmpty else { return [] }

        let startIndex = isHeaderRow(rows[0]) ? 1 : 0
        var dishes: [ParsedDish] = []

        for i in startIndex..<rows.count {
            let columns = rows[i]
            guard columns.count >= 3 else { continue }

            let name = columns[0].trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { continue }

            let category = matchCategory(columns[1].trimmingCharacters(in: .whitespaces))
            let ingredients = columns[2]
                .components(separatedBy: "+")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .map { parseIngredient($0) }

            dishes.append(ParsedDish(name: name, category: category, ingredients: ingredients))
        }

        return dishes
    }

    // MARK: - Ingredient Parsing

    private static let unitPattern = "(?:g|kg|ml|l|unidades|uds|cucharadas|cucharaditas|rebanadas|dientes|lonchas|hojas)"

    private static func parseIngredient(_ text: String) -> ParsedIngredient {
        let trimmed = text.trimmingCharacters(in: .whitespaces)

        // Prefix: "2 Tomates", "500g Pollo", "1,5 kg Arroz"
        let prefixRegex = try? NSRegularExpression(
            pattern: #"^(\d+[.,]?\d*)\s*("# + unitPattern + #")?\s+(.+)$"#,
            options: .caseInsensitive
        )
        if let match = prefixRegex?.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
           let qtyRange = Range(match.range(at: 1), in: trimmed),
           let nameRange = Range(match.range(at: 3), in: trimmed) {
            let qty = parseNumber(String(trimmed[qtyRange]))
            let unit = Range(match.range(at: 2), in: trimmed).map { String(trimmed[$0]).lowercased() } ?? "unidades"
            let name = String(trimmed[nameRange])
            let cat = IngredientCategorizer.categorize(name) ?? .otros
            return ParsedIngredient(name: name, quantity: qty, unit: unit, category: cat)
        }

        // Suffix: "Tomates 2", "Pollo 500g"
        let suffixRegex = try? NSRegularExpression(
            pattern: #"^(.+?)\s+(\d+[.,]?\d*)\s*("# + unitPattern + #")?$"#,
            options: .caseInsensitive
        )
        if let match = suffixRegex?.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
           let nameRange = Range(match.range(at: 1), in: trimmed),
           let qtyRange = Range(match.range(at: 2), in: trimmed) {
            let name = String(trimmed[nameRange])
            let qty = parseNumber(String(trimmed[qtyRange]))
            let unit = Range(match.range(at: 3), in: trimmed).map { String(trimmed[$0]).lowercased() } ?? "unidades"
            let cat = IngredientCategorizer.categorize(name) ?? .otros
            return ParsedIngredient(name: name, quantity: qty, unit: unit, category: cat)
        }

        let cat = IngredientCategorizer.categorize(trimmed) ?? .otros
        return ParsedIngredient(name: trimmed, quantity: 1, unit: "unidades", category: cat)
    }

    private static func parseNumber(_ text: String) -> Double {
        Double(text.replacingOccurrences(of: ",", with: ".")) ?? 1
    }

    // MARK: - Helpers

    private static func detectSeparator(_ line: String) -> Character {
        let tabCount = line.filter { $0 == "\t" }.count
        let semicolonCount = line.filter { $0 == ";" }.count
        let commaCount = line.filter { $0 == "," }.count

        if tabCount >= 2 { return "\t" }
        if semicolonCount >= 2 { return ";" }
        return commaCount >= 2 ? "," : ";"
    }

    private static func isHeaderRow(_ columns: [String]) -> Bool {
        let joined = columns.joined(separator: " ").lowercased()
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "es"))
        let headerKeywords = ["plato", "nombre", "dish", "categoria", "category", "ingrediente", "ingredient"]
        return headerKeywords.contains { joined.contains($0) }
    }

    private static func parseCSVLine(_ line: String, separator: Character) -> [String] {
        var columns: [String] = []
        var current = ""
        var inQuotes = false

        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == separator && !inQuotes {
                columns.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        columns.append(current)
        return columns
    }

    private static func matchCategory(_ text: String) -> DishCategory {
        let normalized = text.lowercased()
            .trimmingCharacters(in: .whitespaces)
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "es"))

        for cat in DishCategory.allCases {
            let catNormalized = cat.rawValue.lowercased()
                .folding(options: .diacriticInsensitive, locale: Locale(identifier: "es"))
            if normalized == catNormalized || catNormalized.contains(normalized) || normalized.contains(catNormalized) {
                return cat
            }
        }
        return .otro
    }

    private static func fetchExistingDishNames(context: ModelContext) -> Set<String> {
        let descriptor = FetchDescriptor<Dish>()
        let dishes = (try? context.fetch(descriptor)) ?? []
        return Set(dishes.map { $0.name.lowercased() })
    }

    enum ImportError: LocalizedError {
        case accessDenied
        case invalidEncoding

        var errorDescription: String? {
            switch self {
            case .accessDenied:
                return "No se pudo acceder al archivo."
            case .invalidEncoding:
                return "No se pudo leer el archivo. Asegúrate de que está en formato CSV o texto."
            }
        }
    }
}
