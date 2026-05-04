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
    @State private var showingShoppingList = false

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
                    }
                )
                .padding(.horizontal)

                if !plan.isConfirmed {
                    Button {
                        plan.isConfirmed = true
                        showingShoppingList = true
                    } label: {
                        Label("Confirmar y generar lista de compra", systemImage: "cart.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding()
                } else {
                    Button {
                        showingShoppingList = true
                    } label: {
                        Label("Ver lista de compra", systemImage: "cart")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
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
        .sheet(isPresented: $showingShoppingList) {
            NavigationStack {
                ShoppingListView()
            }
        }
    }

    private func slotFor(day: DayOfWeek, meal: MealType) -> WeekPlanSlot? {
        plan.slots.first { $0.day == day && $0.meal == meal }
    }
}
