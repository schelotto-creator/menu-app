import SwiftUI
import SwiftData

struct DishListView: View {
    @Query(sort: \Dish.name) private var dishes: [Dish]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddDish = false
    @State private var searchText = ""

    private var filteredDishes: [Dish] {
        if searchText.isEmpty { return dishes }
        return dishes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        Group {
            if dishes.isEmpty {
                ContentUnavailableView(
                    "No hay platos",
                    systemImage: "fork.knife",
                    description: Text("Añade tu primer plato para empezar")
                )
            } else {
                List {
                    ForEach(filteredDishes) { dish in
                        NavigationLink(value: dish) {
                            VStack(alignment: .leading) {
                                Text(dish.name)
                                    .font(.headline)
                                Text("\(dish.ingredients.count) ingredientes")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteDishes)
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
            DishFormView()
        }
    }

    private func deleteDishes(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredDishes[index])
        }
    }
}
