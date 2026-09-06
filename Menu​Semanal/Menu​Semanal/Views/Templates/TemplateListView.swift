import SwiftUI
import SwiftData

struct TemplateListView: View {
    @Query(sort: \MenuTemplate.createdAt, order: .reverse) private var templates: [MenuTemplate]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddTemplate = false
    @State private var newTemplateName = ""
    @State private var searchText = ""

    private var filteredTemplates: [MenuTemplate] {
        if searchText.isEmpty { return templates }
        return templates.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        Group {
            if templates.isEmpty {
                ContentUnavailableView {
                    Label("No hay menús", systemImage: "calendar")
                } description: {
                    Text("Un menú organiza tus platos en 7 días con desayuno, comida y cena. Crea uno para planificar tu semana.")
                } actions: {
                    Button {
                        showingAddTemplate = true
                    } label: {
                        Label("Crear menú", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                List {
                    ForEach(filteredTemplates) { template in
                        NavigationLink(value: template) {
                            HStack(spacing: 12) {
                                let assignedCount = template.slots.filter { $0.dish != nil }.count
                                let progress = Double(assignedCount) / 21.0

                                ZStack {
                                    Circle()
                                        .stroke(.fill.tertiary, lineWidth: 3)
                                    Circle()
                                        .trim(from: 0, to: progress)
                                        .stroke(progress >= 1.0 ? .green : .blue, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                        .rotationEffect(.degrees(-90))
                                    Text("\(assignedCount)")
                                        .font(.caption2.weight(.bold))
                                        .monospacedDigit()
                                }
                                .frame(width: 36, height: 36)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(template.name)
                                        .font(.headline)
                                    Text("\(assignedCount) de 21 platos asignados")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteTemplates)
                }
                .searchable(text: $searchText, prompt: "Buscar menús")
                .readableWidth()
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
                try? modelContext.save()
                newTemplateName = ""
            }
            .disabled(newTemplateName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func deleteTemplates(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredTemplates[index])
        }
    }
}
