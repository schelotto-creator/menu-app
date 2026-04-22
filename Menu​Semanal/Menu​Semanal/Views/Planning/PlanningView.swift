import SwiftUI
import SwiftData

struct PlanningView: View {
    @Query(sort: \MenuTemplate.name) private var templates: [MenuTemplate]
    @Query(sort: \WeekPlan.createdAt, order: .reverse) private var plans: [WeekPlan]
    @Environment(\.modelContext) private var modelContext
    @State private var activePlan: WeekPlan?
    @State private var showingTemplatePicker = false

    var body: some View {
        Group {
            if let plan = activePlan {
                WeekPlanGridView(plan: plan, onConfirmed: {
                    activePlan = nil
                })
            } else if plans.isEmpty && templates.isEmpty {
                ContentUnavailableView(
                    "Sin planificación",
                    systemImage: "list.clipboard",
                    description: Text("Crea menús en la pestaña Menús y luego vuelve aquí para planificar tu semana")
                )
            } else {
                List {
                    if !templates.isEmpty {
                        Section("Crear nuevo plan desde menú") {
                            ForEach(templates) { template in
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

                    if !plans.isEmpty {
                        Section("Planes anteriores") {
                            ForEach(plans) { plan in
                                Button {
                                    activePlan = plan
                                } label: {
                                    VStack(alignment: .leading) {
                                        HStack {
                                            Text(plan.name)
                                                .font(.headline)
                                            if plan.isConfirmed {
                                                Image(systemName: "checkmark.seal.fill")
                                                    .foregroundStyle(.green)
                                            }
                                        }
                                        Text(plan.weekStartDate, style: .date)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .onDelete(perform: deletePlans)
                        }
                    }
                }
            }
        }
        .navigationTitle("Planificación")
    }

    private func createPlan(from template: MenuTemplate) {
        let now = Date()
        let plan = WeekPlan(name: template.name, weekStartDate: now)
        modelContext.insert(plan)

        for slot in template.slots {
            let planSlot = WeekPlanSlot(day: slot.day, meal: slot.meal, dish: slot.dish)
            planSlot.weekPlan = plan
            plan.slots.append(planSlot)
        }

        activePlan = plan
    }

    private func deletePlans(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(plans[index])
        }
    }
}
