import SwiftUI
import SwiftData

struct TemplateDetailView: View {
    @Bindable var template: MenuTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteConfirmation = false
    @State private var selectedDay: DayOfWeek?
    @State private var selectedMeal: MealType?
    @State private var showingSlotPicker = false

    var body: some View {
        ScrollView {
            WeekGridView(
                dishForSlot: { day, meal in
                    slotFor(day: day, meal: meal)?.dish?.name
                },
                onSlotTapped: { day, meal in
                    selectedDay = day
                    selectedMeal = meal
                    showingSlotPicker = true
                }
            )
            .padding()
        }
        .navigationTitle(template.name)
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
        .alert("Eliminar menú", isPresented: $showingDeleteConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                modelContext.delete(template)
                dismiss()
            }
        } message: {
            Text("¿Seguro que quieres eliminar \"\(template.name)\"? Esta acción no se puede deshacer.")
        }
        .sheet(isPresented: $showingSlotPicker) {
            if let day = selectedDay, let meal = selectedMeal,
               let slot = slotFor(day: day, meal: meal) {
                TemplateSlotPickerView(slot: slot, dayName: day.displayName, mealName: meal.displayName)
            }
        }
    }

    private func slotFor(day: DayOfWeek, meal: MealType) -> MenuSlot? {
        template.slots.first { $0.day == day && $0.meal == meal }
    }
}
