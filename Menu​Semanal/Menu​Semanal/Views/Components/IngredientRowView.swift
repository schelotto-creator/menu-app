import SwiftUI

struct IngredientRowView: View {
    @Bindable var ingredient: Ingredient

    static let commonUnits = ["g", "kg", "ml", "L", "unidades", "cucharadas", "cucharaditas", "dientes", "lonchas", "rebanadas"]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Nombre del ingrediente", text: $ingredient.name)
                .font(.headline)

            HStack {
                TextField("Cantidad", value: $ingredient.quantity, format: .number)
                    .frame(width: 70)
                #if os(iOS)
                    .keyboardType(.decimalPad)
                #endif

                Picker("Unidad", selection: $ingredient.unit) {
                    ForEach(Self.commonUnits, id: \.self) { unit in
                        Text(unit).tag(unit)
                    }
                }
                .labelsHidden()

                Picker("Categoría", selection: Binding(
                    get: { ingredient.category },
                    set: { ingredient.category = $0 }
                )) {
                    ForEach(IngredientCategory.allCases) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
                .labelsHidden()
            }
        }
        .padding(.vertical, 4)
    }
}
