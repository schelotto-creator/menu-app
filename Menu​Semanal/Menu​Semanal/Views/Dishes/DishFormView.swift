import SwiftUI
import SwiftData

struct DishFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    var onCreated: ((Dish) -> Void)?
    @State private var name = ""
    @State private var notes = ""
    @State private var category: DishCategory = .otro
    @State private var servings = 4
    @State private var ingredientNames: [String] = [""]

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                nameSection
                notesSection
                ingredientsSection
            }
            // Sin .grouped, el Form de macOS se reparte en dos columnas: la de las
            // etiquetas se queda con casi todo el ancho y los campos acaban en un
            // hilo contra el borde derecho, con los textos cortados.
            .formStyle(.grouped)
            .navigationTitle("Nuevo plato")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Crear", action: createDish)
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
        }
        // Era la única hoja de la app sin tamaño propio; las demás ya lo fijaban.
        #if os(macOS)
        .frame(minWidth: 480, idealWidth: 520, minHeight: 520, idealHeight: 560)
        #endif
    }

    private var nameSection: some View {
        Section {
            TextField("Ej: Tortilla de patatas", text: $name)
                .font(.body.weight(.medium))

            Picker("Categoría", selection: $category) {
                ForEach(DishCategory.allCases) { cat in
                    Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                }
            }

            Stepper(value: $servings, in: 1...20) {
                HStack {
                    Label("Raciones", systemImage: "person.2")
                    Spacer()
                    Text("\(servings)")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
        } header: {
            Text("Nombre del plato")
        } footer: {
            Text("Las cantidades de los ingredientes serán para \(servings) \(servings == 1 ? "ración" : "raciones"). La lista de compra las ajusta sola cuando seáis más o menos.")
        }
    }

    private var notesSection: some View {
        Section {
            TextField("Opcional: tiempo, consejos...", text: $notes, axis: .vertical)
                .lineLimit(2...4)
        } header: {
            Text("Notas")
        }
    }

    private var ingredientsSection: some View {
        Section {
            ForEach(ingredientNames.indices, id: \.self) { index in
                HStack {
                    Image(systemName: "leaf")
                        .foregroundStyle(.green)
                        .font(.caption)
                    TextField("Nombre del ingrediente", text: $ingredientNames[index])
                    if ingredientNames.count > 1 {
                        Button {
                            withAnimation {
                                _ = ingredientNames.remove(at: index)
                            }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Button {
                withAnimation {
                    ingredientNames.append("")
                }
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(.green)
                    Text("Otro ingrediente")
                }
            }
        } header: {
            Text("Ingredientes rápidos")
        } footer: {
            Text("Añade los nombres. Podrás ajustar cantidades y categorías después.")
        }
    }

    private func createDish() {
        let dish = Dish(name: name, notes: notes, category: category, servings: servings)
        for ingredientName in ingredientNames {
            let trimmed = ingredientName.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                let ingredient = Ingredient(name: trimmed, quantity: 1, unit: "unidades", category: .otros)
                dish.ingredients.append(ingredient)
            }
        }
        modelContext.insert(dish)
        try? modelContext.save()
        onCreated?(dish)
        dismiss()
    }
}
