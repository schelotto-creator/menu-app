import SwiftUI
import SwiftData

struct SlotSelection: Identifiable {
    let id = UUID()
    let slot: MenuSlot
    let dayName: String
    let mealName: String
}

struct TemplateDetailView: View {
    @Bindable var template: MenuTemplate
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteConfirmation = false
    @State private var selectedSlot: SlotSelection?
    @State private var didDuplicate = false

    var body: some View {
        ScrollView {
            WeekGridView(
                dishForSlot: { day, meal in
                    slotFor(day: day, meal: meal)?.dish?.name
                },
                onSlotTapped: { day, meal in
                    if let slot = slotFor(day: day, meal: meal) {
                        selectedSlot = SlotSelection(slot: slot, dayName: day.displayName, mealName: meal.displayName)
                    }
                }
            )
            .padding()
        }
        .navigationTitle(template.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    duplicateTemplate()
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
        .alert("Eliminar menú", isPresented: $showingDeleteConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                modelContext.delete(template)
                dismiss()
            }
        } message: {
            Text("¿Seguro que quieres eliminar \"\(template.name)\"? Esta acción no se puede deshacer.")
        }
        .sheet(item: $selectedSlot) { selection in
            TemplateSlotPickerView(slot: selection.slot, dayName: selection.dayName, mealName: selection.mealName)
        }
        .alert("Menú duplicado", isPresented: $didDuplicate) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Se creó \"\(template.name) (copia)\" en tu lista de menús.")
        }
    }

    private func slotFor(day: DayOfWeek, meal: MealType) -> MenuSlot? {
        template.slots.first { $0.day == day && $0.meal == meal }
    }

    private func duplicateTemplate() {
        let copy = MenuTemplate(name: template.name + " (copia)")
        for slot in template.slots {
            let newSlot = MenuSlot(day: slot.day, meal: slot.meal, dish: slot.dish)
            newSlot.template = copy
            copy.slots.append(newSlot)
        }
        modelContext.insert(copy)
        try? modelContext.save()
        didDuplicate = true
    }
}
