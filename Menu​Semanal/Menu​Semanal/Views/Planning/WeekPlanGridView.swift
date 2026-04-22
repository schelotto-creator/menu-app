import SwiftUI
import SwiftData

struct WeekPlanGridView: View {
    @Bindable var plan: WeekPlan
    var onConfirmed: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteConfirmation = false
    @State private var selectedDay: DayOfWeek?
    @State private var selectedMeal: MealType?
    @State private var showingSlotEditor = false
    @State private var showingShoppingList = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if plan.isConfirmed {
                    Label("Plan confirmado", systemImage: "checkmark.seal.fill")
                        .font(.subheadline)
                        .foregroundStyle(.green)
                        .padding(.horizontal)
                }

                WeekGridView(
                    dishForSlot: { day, meal in
                        slotFor(day: day, meal: meal)?.dish?.name
                    },
                    onSlotTapped: plan.isConfirmed ? nil : { day, meal in
                        selectedDay = day
                        selectedMeal = meal
                        showingSlotEditor = true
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
        .sheet(isPresented: $showingSlotEditor) {
            if let day = selectedDay, let meal = selectedMeal,
               let slot = slotFor(day: day, meal: meal) {
                PlanSlotEditorView(slot: slot, dayName: day.displayName, mealName: meal.displayName)
            }
        }
        .sheet(isPresented: $showingShoppingList) {
            NavigationStack {
                ShoppingListView(plan: plan)
            }
        }
    }

    private func slotFor(day: DayOfWeek, meal: MealType) -> WeekPlanSlot? {
        plan.slots.first { $0.day == day && $0.meal == meal }
    }
}
