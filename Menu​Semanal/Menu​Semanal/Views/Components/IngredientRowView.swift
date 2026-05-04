import SwiftUI

struct IngredientRowView: View {
    @Bindable var ingredient: Ingredient

    static let commonUnits = ["g", "kg", "ml", "L", "unidades", "cucharadas", "cucharaditas", "dientes", "lonchas", "rebanadas"]

    private var categoryColor: Color {
        switch ingredient.category {
        case .verduras:     return .green
        case .frutas:       return .orange
        case .carnes:       return .red
        case .pescados:     return .blue
        case .lacteos:      return .cyan
        case .cereales:     return .brown
        case .condimentos:  return .yellow
        case .bebidas:      return .purple
        case .otros:        return .gray
        }
    }

    @State private var userChangedCategory = false

    private var categoryBinding: Binding<IngredientCategory> {
        Binding(
            get: { ingredient.category },
            set: { newValue in
                ingredient.category = newValue
                userChangedCategory = true
            }
        )
    }

    var body: some View {
        HStack(spacing: 8) {
            TextField("Ingrediente", text: $ingredient.name)
                .lineLimit(1)
                .onChange(of: ingredient.name) { _, newName in
                    guard !userChangedCategory else { return }
                    if let detected = IngredientCategorizer.categorize(newName) {
                        ingredient.category = detected
                    }
                }

            TextField("Cant.", value: $ingredient.quantity, format: .number)
                .frame(width: 60)
                .multilineTextAlignment(.trailing)
            #if os(iOS)
                .keyboardType(.decimalPad)
            #endif

            Picker("Unidad", selection: $ingredient.unit) {
                ForEach(Self.commonUnits, id: \.self) { unit in
                    Text(unit).tag(unit)
                }
            }
            .labelsHidden()
            .fixedSize()
            #if os(iOS)
            .pickerStyle(.menu)
            #endif

            Picker("Categoría", selection: categoryBinding) {
                ForEach(IngredientCategory.allCases) { cat in
                    Label(cat.rawValue, systemImage: "circle.fill")
                        .tint(colorFor(cat))
                        .tag(cat)
                }
            }
            .labelsHidden()
            .fixedSize()
            #if os(iOS)
            .pickerStyle(.menu)
            #endif
        }
    }

    private func colorFor(_ cat: IngredientCategory) -> Color {
        switch cat {
        case .verduras:     return .green
        case .frutas:       return .orange
        case .carnes:       return .red
        case .pescados:     return .blue
        case .lacteos:      return .cyan
        case .cereales:     return .brown
        case .condimentos:  return .yellow
        case .bebidas:      return .purple
        case .otros:        return .gray
        }
    }
}
