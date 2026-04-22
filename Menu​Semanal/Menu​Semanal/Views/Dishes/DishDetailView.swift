import SwiftUI
import SwiftData

struct DishDetailView: View {
    @Bindable var dish: Dish
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteConfirmation = false

    var body: some View {
        Form {
            Section("Nombre") {
                TextField("Nombre del plato", text: $dish.name)
            }

            Section("Notas") {
                TextField("Notas opcionales", text: $dish.notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section {
                ForEach(dish.ingredients) { ingredient in
                    IngredientRowView(ingredient: ingredient)
                }
                .onDelete(perform: deleteIngredients)

                Button {
                    let ingredient = Ingredient(name: "", quantity: 1, unit: "g", category: .otros)
                    dish.ingredients.append(ingredient)
                } label: {
                    Label("Añadir ingrediente", systemImage: "plus.circle")
                }
            } header: {
                Text("Ingredientes (\(dish.ingredients.count))")
            }
        }
        .navigationTitle(dish.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Eliminar", systemImage: "trash")
                }
            }
        }
        .alert("Eliminar plato", isPresented: $showingDeleteConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                modelContext.delete(dish)
                dismiss()
            }
        } message: {
            Text("¿Seguro que quieres eliminar \"\(dish.name)\"? Esta acción no se puede deshacer.")
        }
    }

    private func deleteIngredients(at offsets: IndexSet) {
        for index in offsets {
            let ingredient = dish.ingredients[index]
            dish.ingredients.remove(at: index)
            modelContext.delete(ingredient)
        }
    }
}
