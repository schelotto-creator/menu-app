import SwiftUI
import SwiftData

struct ShoppingListView: View {
    var plan: WeekPlan?
    @Query(sort: \WeekPlan.createdAt, order: .reverse) private var allPlans: [WeekPlan]

    private var activePlan: WeekPlan? {
        plan ?? allPlans.first(where: { $0.isConfirmed })
    }

    private var sections: [ShoppingSection] {
        guard let activePlan else { return [] }
        return ShoppingListGenerator.generate(from: activePlan)
    }

    var body: some View {
        Group {
            if let activePlan {
                if sections.isEmpty {
                    ContentUnavailableView(
                        "Lista vacía",
                        systemImage: "cart",
                        description: Text("El plan \"\(activePlan.name)\" no tiene platos con ingredientes asignados")
                    )
                } else {
                    List {
                        ForEach(sections) { section in
                            Section(section.category.rawValue) {
                                ForEach(section.items) { item in
                                    ShoppingListRow(item: item)
                                }
                            }
                        }
                    }
                }
            } else {
                ContentUnavailableView(
                    "Sin lista de compra",
                    systemImage: "cart",
                    description: Text("Confirma un plan semanal en la pestaña Planificación para generar la lista de compra")
                )
            }
        }
        .navigationTitle("Lista de compra")
    }
}
