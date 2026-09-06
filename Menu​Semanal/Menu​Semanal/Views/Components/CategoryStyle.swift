import SwiftUI

extension IngredientCategory {
    var icon: String {
        switch self {
        case .verduras:    return "carrot"
        case .frutas:      return "apple.logo"
        case .carnes:      return "flame"
        case .pescados:    return "fish"
        case .lacteos:     return "drop"
        case .cereales:    return "leaf"
        case .condimentos: return "sparkles"
        case .bebidas:     return "cup.and.saucer"
        case .otros:       return "shippingbox"
        }
    }

    var color: Color {
        switch self {
        case .verduras:    return .green
        case .frutas:      return .orange
        case .carnes:      return .red
        case .pescados:    return .blue
        case .lacteos:     return .cyan
        case .cereales:    return .brown
        case .condimentos: return .yellow
        case .bebidas:     return .purple
        case .otros:       return .gray
        }
    }
}
