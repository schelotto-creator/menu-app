import SwiftUI
import SwiftData

struct TemplateSlotPickerView: View {
    @Bindable var slot: MenuSlot
    let dayName: String
    let mealName: String

    @Query(sort: \Dish.name) private var dishes: [Dish]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var filteredDishes: [Dish] {
        if searchText.isEmpty { return dishes }
        return dishes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {

                Section {
                    Button {
                        slot.dish = nil
                        dismiss()
                    } label: {
                        HStack {
                            Text("Sin asignar")
                                .foregroundStyle(.secondary)
                            Spacer()
                            if slot.dish == nil {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.tint)
                            }
                        }
                    }
                }

                Section("Platos disponibles") {
                    if dishes.isEmpty {
                        Text("No hay platos creados. Ve a la pestaña Platos para crear alguno.")
                            .foregroundStyle(.secondary)
                    } else if filteredDishes.isEmpty {
                        Text("No se encontraron platos con \"\(searchText)\"")
                            .foregroundStyle(.secondary)
                    }
                    if !dishes.isEmpty {
                        ForEach(filteredDishes) { dish in
                            Button {
                                slot.dish = dish
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(dish.name)
                                        Text("\(dish.ingredients.count) ingredientes")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if slot.dish?.persistentModelID == dish.persistentModelID {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.tint)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Buscar platos")
            .navigationTitle("\(dayName) - \(mealName)")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 450)
        #endif
    }
}
