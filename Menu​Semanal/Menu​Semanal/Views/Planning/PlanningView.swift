import SwiftUI
import SwiftData

struct PlanningView: View {
    @Query(sort: \MenuTemplate.name) private var templates: [MenuTemplate]
    @Query(sort: \WeekPlan.createdAt, order: .reverse) private var plans: [WeekPlan]
    @Environment(\.modelContext) private var modelContext
    @State private var activePlan: WeekPlan?
    @State private var showingTemplatePicker = false
    @State private var searchText = ""

    private var filteredTemplates: [MenuTemplate] {
        if searchText.isEmpty { return templates }
        return templates.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    private var filteredPlans: [WeekPlan] {
        if searchText.isEmpty { return plans }
        return plans.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        Group {
            if let plan = activePlan {
                WeekPlanGridView(plan: plan, onConfirmed: {
                    activePlan = nil
                })
            } else if plans.isEmpty && templates.isEmpty {
                ContentUnavailableView {
                    Label("Sin planificación", systemImage: "list.clipboard")
                } description: {
                    Text("Para planificar tu semana, primero necesitas crear un menú en la pestaña Menús con tus platos asignados.")
                }
            } else {
                List {
                    if !filteredTemplates.isEmpty {
                        Section("Crear nuevo plan desde menú") {
                            ForEach(filteredTemplates) { template in
                                Button {
                                    createPlan(from: template)
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(template.name)
                                                .font(.headline)
                                            let count = template.slots.filter { $0.dish != nil }.count
                                            Text("\(count) platos asignados")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: "arrow.right.circle")
                                            .foregroundStyle(.tint)
                                    }
                                }
                            }
                        }
                    }

                    if !filteredPlans.isEmpty {
                        Section("Planes anteriores") {
                            ForEach(filteredPlans) { plan in
                                Button {
                                    activePlan = plan
                                } label: {
                                    HStack(spacing: 12) {
                                        // Status badge
                                        Image(systemName: plan.isConfirmed ? "checkmark.circle.fill" : "circle.dashed")
                                            .font(.title3)
                                            .foregroundStyle(plan.isConfirmed ? .green : .orange)

                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(plan.name)
                                                .font(.body.weight(.medium))

                                            HStack(spacing: 8) {
                                                // Relative date
                                                Text(plan.createdAt, style: .relative)
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)

                                                Text("·")
                                                    .foregroundStyle(.tertiary)

                                                // Meals assigned count
                                                let assigned = plan.slots.filter { $0.dish != nil }.count
                                                Text("\(assigned)/21 platos")
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }

                                            // Status label
                                            Text(plan.isConfirmed ? "Confirmado" : "Borrador")
                                                .font(.caption2.weight(.medium))
                                                .foregroundStyle(plan.isConfirmed ? .green : .orange)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 1)
                                                .background(
                                                    (plan.isConfirmed ? Color.green : Color.orange).opacity(0.12),
                                                    in: Capsule()
                                                )
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundStyle(.tertiary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                            .onDelete(perform: deletePlans)
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Buscar menús y planes")
            }
        }
        .navigationTitle("Planificación")
    }

    private func createPlan(from template: MenuTemplate) {
        let now = Date()
        let plan = WeekPlan(name: template.name, weekStartDate: now)
        modelContext.insert(plan)
        try? modelContext.save()

        for slot in template.slots {
            let planSlot = WeekPlanSlot(day: slot.day, meal: slot.meal, dish: slot.dish)
            planSlot.weekPlan = plan
            plan.slots.append(planSlot)
        }

        activePlan = plan
    }

    private func deletePlans(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredPlans[index])
        }
    }
}
