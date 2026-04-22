import SwiftUI
import SwiftData

struct TemplateListView: View {
    @Query(sort: \MenuTemplate.createdAt, order: .reverse) private var templates: [MenuTemplate]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddTemplate = false
    @State private var newTemplateName = ""

    var body: some View {
        Group {
            if templates.isEmpty {
                ContentUnavailableView(
                    "No hay menús",
                    systemImage: "calendar",
                    description: Text("Crea tu primer menú semanal")
                )
            } else {
                List {
                    ForEach(templates) { template in
                        NavigationLink(value: template) {
                            VStack(alignment: .leading) {
                                Text(template.name)
                                    .font(.headline)
                                let assignedCount = template.slots.filter { $0.dish != nil }.count
                                Text("\(assignedCount) de 21 platos asignados")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteTemplates)
                }
            }
        }
        .navigationTitle("Menús")
        .navigationDestination(for: MenuTemplate.self) { template in
            TemplateDetailView(template: template)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddTemplate = true
                } label: {
                    Label("Añadir", systemImage: "plus")
                }
            }
        }
        .alert("Nuevo menú", isPresented: $showingAddTemplate) {
            TextField("Nombre del menú", text: $newTemplateName)
            Button("Cancelar", role: .cancel) { newTemplateName = "" }
            Button("Crear") {
                let template = MenuTemplate(name: newTemplateName)
                // Create all 21 slots (7 days x 3 meals)
                for day in DayOfWeek.allCases {
                    for meal in MealType.allCases {
                        let slot = MenuSlot(day: day, meal: meal)
                        slot.template = template
                        template.slots.append(slot)
                    }
                }
                modelContext.insert(template)
                newTemplateName = ""
            }
            .disabled(newTemplateName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func deleteTemplates(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(templates[index])
        }
    }
}
