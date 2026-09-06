import SwiftUI
import SwiftData

struct DishDetailView: View {
    @Bindable var dish: Dish
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteConfirmation = false
    @State private var duplicatedDish: Dish?

    private var usedInTemplates: [MenuTemplate] {
        let templates = dish.menuSlots.compactMap(\.template)
        var seen = Set<PersistentIdentifier>()
        return templates.filter { seen.insert($0.persistentModelID).inserted }
    }

    private var usedInPlans: [WeekPlan] {
        let plans = dish.weekPlanSlots.compactMap(\.weekPlan)
        var seen = Set<PersistentIdentifier>()
        return plans.filter { seen.insert($0.persistentModelID).inserted }
    }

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
                Stepper(value: $dish.servings, in: 1...20) {
                    HStack {
                        Label("Raciones", systemImage: "person.2")
                        Spacer()
                        Text("\(dish.servings)")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            } header: {
                Text("Raciones")
            } footer: {
                Text("Las cantidades de abajo son para \(dish.servings) \(dish.servings == 1 ? "ración" : "raciones"). En cada comida del plan puedes decir cuántos coméis y la lista de compra se ajusta sola.")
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
            if !usedInTemplates.isEmpty {
                Section("Usado en menús") {
                    ForEach(usedInTemplates, id: \.name) { template in
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundStyle(.blue)
                            Text(template.name)
                            Spacer()
                            let count = dish.menuSlots.filter { $0.template === template }.count
                            Text("\(count)x")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !usedInPlans.isEmpty {
                Section("Usado en planes") {
                    ForEach(usedInPlans, id: \.name) { plan in
                        HStack {
                            Image(systemName: plan.isConfirmed ? "checkmark.circle.fill" : "circle.dashed")
                                .foregroundStyle(plan.isConfirmed ? .green : .orange)
                            Text(plan.name)
                            Spacer()
                            let count = dish.weekPlanSlots.filter { $0.weekPlan === plan }.count
                            Text("\(count)x")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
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
        let copy = Dish(name: dish.name + " (copia)", notes: dish.notes, category: dish.dishCategory, servings: dish.servings)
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
