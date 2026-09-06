import Foundation

/// Escala las cantidades de un plato al número real de comensales y las redondea
/// a algo que se pueda comprar de verdad (no 2,25 huevos ni 137,5 g de arroz).
enum PortionScaler {

    /// Unidades que solo tienen sentido enteras: se redondea siempre hacia arriba.
    private static let wholeUnits: Set<String> = [
        "unidad", "unidades", "ud", "uds", "u",
        "diente", "dientes",
        "loncha", "lonchas",
        "rebanada", "rebanadas",
        "lata", "latas",
        "sobre", "sobres",
        "hoja", "hojas",
        "ramita", "ramitas"
    ]

    /// Unidades de cocina que admiten medias medidas.
    private static let halfStepUnits: Set<String> = [
        "cucharada", "cucharadas",
        "cucharadita", "cucharaditas",
        "pizca", "pizcas",
        "vaso", "vasos",
        "taza", "tazas"
    ]

    /// Unidades pequeñas de peso/volumen: se redondean a múltiplos de 5 cuando la cantidad es grande.
    private static let fineUnits: Set<String> = ["g", "gr", "gramo", "gramos", "ml", "cc"]

    /// Multiplica una cantidad por el factor de escala, sin redondear.
    /// El redondeo se hace al final, sobre el total sumado de la lista.
    static func scaled(_ quantity: Double, factor: Double) -> Double {
        guard factor.isFinite, factor > 0 else { return quantity }
        return quantity * factor
    }

    /// Redondea una cantidad ya sumada a un valor comprable, según su unidad.
    static func rounded(_ quantity: Double, unit: String) -> Double {
        guard quantity > 0 else { return 0 }
        let u = unit.lowercased().trimmingCharacters(in: .whitespaces)

        if wholeUnits.contains(u) {
            return max(1, quantity.rounded(.up))
        }

        if halfStepUnits.contains(u) {
            return max(0.5, (quantity * 2).rounded() / 2)
        }

        if fineUnits.contains(u) {
            if quantity >= 20 {
                return max(5, (quantity / 5).rounded() * 5)
            }
            return max(1, quantity.rounded())
        }

        // kg, L y cualquier unidad desconocida: dos decimales.
        return (quantity * 100).rounded() / 100
    }

    /// Factor de escala de un plato para un número de comensales dado.
    static func factor(dish: Dish?, diners: Int) -> Double {
        guard let dish, dish.servings > 0, diners > 0 else { return 1 }
        return Double(diners) / Double(dish.servings)
    }

    /// Texto corto para mostrar el escalado en la interfaz ("×1,5", "sin cambios").
    static func description(factor: Double) -> String? {
        guard abs(factor - 1) > 0.001 else { return nil }
        let f = NumberFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = 2
        let value = f.string(from: NSNumber(value: factor)) ?? String(format: "%.2f", factor)
        return "×\(value)"
    }
}
