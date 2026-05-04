import SwiftUI
import SwiftData

struct DishListView: View {
    @Query(sort: \Dish.name) private var dishes: [Dish]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddDish = false
    @State private var searchText = ""
    @State private var selectedDish: Dish?

    private var filteredDishes: [Dish] {
        if searchText.isEmpty { return dishes }
        return dishes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    private var groupedByCategory: [(category: DishCategory, dishes: [Dish])] {
        let byCategory = Dictionary(grouping: filteredDishes) { $0.dishCategory }
        return DishCategory.allCases.compactMap { cat in
            guard let items = byCategory[cat], !items.isEmpty else { return nil }
            return (category: cat, dishes: items.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
        }
    }

    var body: some View {
        Group {
            if dishes.isEmpty {
                ContentUnavailableView {
                    Label("No hay platos", systemImage: "fork.knife")
                } description: {
                    Text("Los platos son las recetas que asignarás a tu menú semanal. Empieza creando tu primer plato.")
                } actions: {
                    Button {
                        showingAddDish = true
                    } label: {
                        Label("Crear plato", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                List {
                    ForEach(groupedByCategory, id: \.category) { group in
                        Section {
                            ForEach(group.dishes) { dish in
                                NavigationLink(value: dish) {
                                    dishRow(dish)
                                }
                            }
                            .onDelete { offsets in
                                deleteDishes(group.dishes, at: offsets)
                            }
                        } header: {
                            Label(group.category.rawValue, systemImage: group.category.icon)
                        }
                    }
                }
                .searchable(text: $searchText, prompt: "Buscar platos")
            }
        }
        .navigationTitle("Platos")
        .navigationDestination(for: Dish.self) { dish in
            DishDetailView(dish: dish)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddDish = true
                } label: {
                    Label("Añadir", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddDish) {
            DishFormView { dish in
                selectedDish = dish
            }
        }
        .navigationDestination(item: $selectedDish) { dish in
            DishDetailView(dish: dish)
        }
    }

    private func dishRow(_ dish: Dish) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(dish.name)
                .font(.body.weight(.medium))

            if dish.ingredients.isEmpty {
                Text("Sin ingredientes")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            } else {
                let preview = dish.ingredients.prefix(3).map(\.name).filter { !$0.isEmpty }.joined(separator: ", ")
                let remaining = max(0, dish.ingredients.count - 3)

                HStack(spacing: 4) {
                    Image(systemName: "leaf")
                        .font(.caption2)
                        .foregroundStyle(.green)
                    Text(preview + (remaining > 0 ? " +\(remaining)" : ""))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func deleteDishes(_ sectionDishes: [Dish], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sectionDishes[index])
        }
    }
}
