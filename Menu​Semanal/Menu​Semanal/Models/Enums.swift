import Foundation

// MARK: - Day of Week

enum DayOfWeek: Int, Codable, CaseIterable, Identifiable {
    case lunes = 1
    case martes = 2
    case miercoles = 3
    case jueves = 4
    case viernes = 5
    case sabado = 6
    case domingo = 7

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .lunes:     return "Lunes"
        case .martes:    return "Martes"
        case .miercoles: return "Miércoles"
        case .jueves:    return "Jueves"
        case .viernes:   return "Viernes"
        case .sabado:    return "Sábado"
        case .domingo:   return "Domingo"
        }
    }
}

// MARK: - Meal Type

enum MealType: Int, Codable, CaseIterable, Identifiable {
    case desayuno = 1
    case comida = 2
    case cena = 3

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .desayuno: return "Desayuno"
        case .comida:   return "Comida"
        case .cena:     return "Cena"
        }
    }
}

// MARK: - Dish Category

enum DishCategory: String, Codable, CaseIterable, Identifiable {
    case carne = "Carne"
    case pescado = "Pescado"
    case pasta = "Pasta"
    case legumbres = "Legumbres"
    case sopa = "Sopa / Crema"
    case ensalada = "Ensalada"
    case desayuno = "Desayuno"
    case postre = "Postre"
    case otro = "Otro"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .carne:      return "flame"
        case .pescado:    return "fish"
        case .pasta:      return "fork.knife"
        case .legumbres:  return "leaf"
        case .sopa:       return "cup.and.saucer"
        case .ensalada:   return "carrot"
        case .desayuno:   return "sunrise"
        case .postre:     return "birthday.cake"
        case .otro:       return "ellipsis.circle"
        }
    }
}

// MARK: - Ingredient Category

enum IngredientCategory: String, Codable, CaseIterable, Identifiable {
    case verduras = "Verduras"
    case frutas = "Frutas"
    case carnes = "Carnes"
    case pescados = "Pescados"
    case lacteos = "Lácteos"
    case cereales = "Cereales y legumbres"
    case condimentos = "Condimentos y especias"
    case bebidas = "Bebidas"
    case otros = "Otros"

    var id: String { rawValue }
}
