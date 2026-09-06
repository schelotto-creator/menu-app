import SwiftUI
import SwiftData

struct PlanSlotSelection: Identifiable {
    let id = UUID()
    let slot: WeekPlanSlot
    let dayName: String
    let mealName: String
}

struct WeekPlanGridView: View {
    @Bindable var plan: WeekPlan
    /// Devuelve el control al calendario. Esta vista no se presenta de forma modal,
    /// así que `dismiss()` no sirve: hay que avisar a PlanningView.
    var onClose: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var showingDeleteConfirmation = false
    @State private var showingUnconfirmConfirmation = false
    @State private var selectedSlot: PlanSlotSelection?
    @State private var showingListGenerated = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if plan.isConfirmed {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                        Text("Plan confirmado")
                            .font(.subheadline.weight(.medium))

                        Spacer()

                        Button {
                            showingUnconfirmConfirmation = true
                        } label: {
                            Text("Editar")
                                .font(.caption.weight(.medium))
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding(.horizontal)
                }

                dinersBar

                WeekGridView(
                    dishForSlot: { day, meal in
                        slotFor(day: day, meal: meal)?.dish?.name
                    },
                    dinersForSlot: { day, meal in
                        guard let slot = slotFor(day: day, meal: meal), slot.dish != nil else { return nil }
                        return SlotDiners(
                            count: slot.diners,
                            isOwn: slot.dinersOverride != nil,
                            planCount: plan.diners
                        )
                    },
                    // Cuántos coméis es logística, no composición del menú: se puede
                    // ajustar también con el plan ya confirmado, sin desconfirmarlo.
                    onDinersChange: { day, meal, value in
                        slotFor(day: day, meal: meal)?.dinersOverride = value
                    },
                    onSlotTapped: plan.isConfirmed ? nil : { day, meal in
                        if let slot = slotFor(day: day, meal: meal) {
                            selectedSlot = PlanSlotSelection(slot: slot, dayName: day.displayName, mealName: meal.displayName)
                        }
                    },
                    onSlotSwap: plan.isConfirmed ? nil : { sourceDay, sourceMeal, targetDay, targetMeal in
                        swapSlots(sourceDay: sourceDay, sourceMeal: sourceMeal, targetDay: targetDay, targetMeal: targetMeal)
                    }
                )
                .padding(.horizontal)

                if !plan.isConfirmed {
                    Button {
                        plan.isConfirmed = true
                        generateShoppingList()
                    } label: {
                        Label("Confirmar y generar lista de compra", systemImage: "cart.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding()
                }
            }
            .readableWidth(1100)
        }
        .navigationTitle(plan.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    onClose()
                } label: {
                    Label("Planes", systemImage: "chevron.left")
                }
                .help("Volver al calendario")
            }
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Eliminar", systemImage: "trash")
                }
            }
        }
        .alert("Eliminar planificación", isPresented: $showingDeleteConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                modelContext.delete(plan)
                onClose()
            }
        } message: {
            Text("¿Seguro que quieres eliminar \"\(plan.name)\"? Esta acción no se puede deshacer.")
        }
        .alert("Desconfirmar plan", isPresented: $showingUnconfirmConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Desconfirmar") {
                withAnimation {
                    plan.isConfirmed = false
                }
            }
        } message: {
            Text("Podrás editar los platos del plan. La lista de compra se actualizará cuando vuelvas a confirmar.")
        }
        .sheet(item: $selectedSlot) { selection in
            PlanSlotEditorView(slot: selection.slot, dayName: selection.dayName, mealName: selection.mealName)
        }
        .alert("Lista de compra generada", isPresented: $showingListGenerated) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Se ha creado la lista de compra. Puedes verla en la pestaña Lista de compra.")
        }
    }

    /// Comensales por defecto de la semana. Cada comida puede llevar su propia excepción
    /// desde el editor del hueco.
    @ViewBuilder
    private var dinersBar: some View {
        HStack(spacing: 10) {
            Label("Comensales", systemImage: "person.2.fill")
                .font(.subheadline.weight(.medium))

            Stepper(value: $plan.diners, in: 1...20) {
                Text("\(plan.diners)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
            .fixedSize()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.fill.quaternary)
        )
        // Pastilla que abraza su contenido: estirada de lado a lado, el número
        // acababa a un palmo de su etiqueta.
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.top, 4)
    }

    private func generateShoppingList() {
        let savedList = ShoppingListGenerator.createSavedList(from: plan)
        modelContext.insert(savedList)
        try? modelContext.save()
        showingListGenerated = true
    }

    private func swapSlots(sourceDay: DayOfWeek, sourceMeal: MealType, targetDay: DayOfWeek, targetMeal: MealType) {
        guard let sourceSlot = slotFor(day: sourceDay, meal: sourceMeal),
              let targetSlot = slotFor(day: targetDay, meal: targetMeal) else { return }
        let temp = sourceSlot.dish
        sourceSlot.dish = targetSlot.dish
        targetSlot.dish = temp
    }

    private func slotFor(day: DayOfWeek, meal: MealType) -> WeekPlanSlot? {
        plan.slots.first { $0.day == day && $0.meal == meal }
    }
}
