import SwiftUI
import SwiftData

struct PlanSlotEditorView: View {
    @Bindable var slot: WeekPlanSlot
    let dayName: String
    let mealName: String

    @Query(sort: \Dish.name) private var dishes: [Dish]
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var planDiners: Int { slot.weekPlan?.diners ?? 4 }

    /// Activar el interruptor fija los comensales de esta comida; apagarlo vuelve a los del plan.
    private var usesOwnDiners: Binding<Bool> {
        Binding(
            get: { slot.dinersOverride != nil },
            set: { slot.dinersOverride = $0 ? planDiners : nil }
        )
    }

    private var ownDiners: Binding<Int> {
        Binding(
            get: { slot.dinersOverride ?? planDiners },
            set: { slot.dinersOverride = max(1, $0) }
        )
    }

    private var filteredDishes: [Dish] {
        if searchText.isEmpty { return dishes }
        return dishes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    @ViewBuilder
    private var dinersSection: some View {
        Section {
            Toggle("Comensales distintos", isOn: usesOwnDiners)

            if slot.dinersOverride != nil {
                Stepper(value: ownDiners, in: 1...20) {
                    HStack {
                        Text("Comen")
                        Spacer()
                        Text("\(slot.diners)")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            }
        } header: {
            Text("Comensales")
        } footer: {
            if let dish = slot.dish {
                Text("\(dish.name) está dado de alta para \(dish.servings) \(dish.servings == 1 ? "ración" : "raciones"). Para \(slot.diners) las cantidades se ajustan solas en la lista de compra.")
            } else {
                Text("Por defecto se usan los \(planDiners) del plan. Actívalo solo si esta comida es distinta.")
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                dinersSection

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
