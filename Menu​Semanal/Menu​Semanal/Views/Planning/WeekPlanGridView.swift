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
    var onConfirmed: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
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

                WeekGridView(
                    dishForSlot: { day, meal in
                        slotFor(day: day, meal: meal)?.dish?.name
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
        }
        .navigationTitle(plan.name)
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
        .alert("Eliminar planificación", isPresented: $showingDeleteConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                modelContext.delete(plan)
                dismiss()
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
