import SwiftUI
import SwiftData

struct DishDetailView: View {
    @Bindable var dish: Dish
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteConfirmation = false
    @State private var duplicatedDish: Dish?

    var body: some View {
        List {
            Section("Nombre") {
                TextField("Nombre del plato", text: $dish.name)
                    .font(.body.weight(.medium))

                Picker("Categoría", selection: $dish.dishCategory) {
                    ForEach(DishCategory.allCases) { cat in
                        Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                    }
                }
            }

            Section {
                TextField("Tiempo de preparación, consejos, variantes...", text: $dish.notes, axis: .vertical)
                    .lineLimit(3...6)
            } header: {
                Text("Notas")
            } footer: {
                Text("Añade cualquier detalle útil sobre la preparación.")
            }

            Section {
                if dish.ingredients.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "carrot")
                            .font(.title2)
                            .foregroundStyle(.orange)
                        Text("Sin ingredientes")
                            .font(.subheadline.weight(.medium))
                        Text("Añade ingredientes para generar la lista de compra automáticamente.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                } else {
                    ForEach(dish.ingredients) { ingredient in
                        IngredientRowView(ingredient: ingredient)
                    }
                    .onDelete(perform: deleteIngredients)
                }

                Button {
                    withAnimation {
                        let ingredient = Ingredient(name: "", quantity: 1, unit: "g", category: .otros)
                        dish.ingredients.append(ingredient)
                    }
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.green)
                        Text("Añadir ingrediente")
                            .foregroundStyle(.primary)
                    }
                }
            } header: {
                HStack {
                    Text("Ingredientes")
                    Spacer()
                    if !dish.ingredients.isEmpty {
                        Text("\(dish.ingredients.count)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(.blue, in: Capsule())
                    }
                }
            }
        }
        .navigationTitle(dish.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        #if os(macOS)
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity, alignment: .center)
        #endif
        .toolbar {
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    duplicateDish()
                } label: {
                    Label("Duplicar", systemImage: "doc.on.doc")
                }
            }
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Eliminar", systemImage: "trash")
                }
            }
        }
        .navigationDestination(item: $duplicatedDish) { newDish in
            DishDetailView(dish: newDish)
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

    private func duplicateDish() {
        let copy = Dish(name: dish.name + " (copia)", notes: dish.notes, category: dish.dishCategory)
        for ingredient in dish.ingredients {
            let newIngredient = Ingredient(
                name: ingredient.name,
                quantity: ingredient.quantity,
                unit: ingredient.unit,
                category: ingredient.category
            )
            copy.ingredients.append(newIngredient)
        }
        modelContext.insert(copy)
        try? modelContext.save()
        duplicatedDish = copy
    }

    private func deleteIngredients(at offsets: IndexSet) {
        withAnimation {
            for index in offsets.sorted().reversed() {
                let ingredient = dish.ingredients[index]
                dish.ingredients.remove(at: index)
                modelContext.delete(ingredient)
            }
        }
    }
}
