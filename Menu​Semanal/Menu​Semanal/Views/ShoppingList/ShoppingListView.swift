import SwiftUI
import SwiftData

struct ShoppingListView: View {
    @Query(sort: \SavedShoppingList.createdAt, order: .reverse) private var savedLists: [SavedShoppingList]
    @Query(sort: \WeekPlan.createdAt, order: .reverse) private var allPlans: [WeekPlan]
    @Environment(\.modelContext) private var modelContext
    @State private var newItemName = ""
    @State private var showingDeleteConfirmation = false

    private var activeList: SavedShoppingList? {
        savedLists.first
    }

    private var pendingPlan: WeekPlan? {
        guard let plan = allPlans.first(where: { $0.isConfirmed }) else { return nil }
        if savedLists.contains(where: { $0.planName == plan.name }) { return nil }
        return plan
    }

    private var groupedItems: [(category: IngredientCategory, items: [SavedShoppingItem])] {
        guard let list = activeList else { return [] }
        let generated = list.items.filter { !$0.isManual }
        let byCategory = Dictionary(grouping: generated) { $0.category }
        return IngredientCategory.allCases.compactMap { cat in
            guard let items = byCategory[cat], !items.isEmpty else { return nil }
            return (category: cat, items: items.sorted { $0.order < $1.order })
        }
    }

    private var manualItems: [SavedShoppingItem] {
        guard let list = activeList else { return [] }
        return list.items.filter { $0.isManual }.sorted { $0.order < $1.order }
    }

    private var totalItems: Int {
        activeList?.items.count ?? 0
    }

    private var checkedCount: Int {
        activeList?.items.filter(\.isChecked).count ?? 0
    }

    private var hasContent: Bool {
        activeList != nil && totalItems > 0
    }

    var body: some View {
        Group {
            if hasContent {
                listContent
            } else if pendingPlan != nil {
                generatePrompt
            } else if activeList != nil {
                emptyListState
            } else {
                noPlanState
            }
        }
        .navigationTitle("Lista de compra")
        .toolbar { toolbarContent }
        .alert("Borrar lista de compra", isPresented: $showingDeleteConfirmation) {
            Button("Cancelar", role: .cancel) { }
            Button("Borrar", role: .destructive) {
                clearList()
            }
        } message: {
            Text("Se borrará la lista completa. Esta acción no se puede deshacer.")
        }
    }

    private var generatePrompt: some View {
        ContentUnavailableView {
            Label("Plan confirmado", systemImage: "checkmark.circle")
        } description: {
            Text("Genera la lista de compra a partir de tu plan confirmado.")
        } actions: {
            Button {
                generateList()
            } label: {
                Label("Generar lista", systemImage: "cart.badge.plus")
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var emptyListState: some View {
        ContentUnavailableView {
            Label("Lista vacía", systemImage: "cart")
        } description: {
            Text("Puedes añadir items manualmente.")
        } actions: {
            addItemField
        }
    }

    private var noPlanState: some View {
        ContentUnavailableView(
            "Sin lista de compra",
            systemImage: "cart",
            description: Text("Confirma un plan semanal en la pestaña Planificación para generar la lista de compra")
        )
    }

    private var listContent: some View {
        List {
            if totalItems > 0 {
                Section {
                    HStack {
                        ProgressView(value: Double(checkedCount), total: Double(totalItems))
                            .tint(.green)
                        Text("\(checkedCount)/\(totalItems)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            }

            ForEach(groupedItems, id: \.category) { group in
                Section(group.category.rawValue) {
                    ForEach(group.items) { item in
                        savedItemRow(item: item)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteItem(item)
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                            }
                    }
                }
            }

            if !manualItems.isEmpty {
                Section("Añadidos a mano") {
                    ForEach(manualItems) { item in
                        savedItemRow(item: item)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteItem(item)
                                } label: {
                                    Label("Eliminar", systemImage: "trash")
                                }
                            }
                    }
                }
            }

            Section {
                addItemField
            }
        }
    }

    private func savedItemRow(item: SavedShoppingItem) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                item.isChecked.toggle()
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isChecked ? .green : .secondary)

                Text(item.name)
                    .strikethrough(item.isChecked)
                    .foregroundStyle(item.isChecked ? .secondary : .primary)

                Spacer()

                if !item.isManual {
                    Text(formattedQuantity(item))
                        .font(.subheadline)
                        .foregroundStyle(item.isChecked ? .tertiary : .secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var addItemField: some View {
        HStack {
            Image(systemName: "plus.circle.fill")
                .foregroundStyle(.green)
            TextField("Añadir item...", text: $newItemName)
                .onSubmit {
                    addManualItem()
                }
            if !newItemName.isEmpty {
                Button("Añadir") {
                    addManualItem()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if hasContent {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(
                    item: shareText,
                    subject: Text("Lista de compra"),
                    message: Text("Mi lista de compra semanal")
                ) {
                    Label("Compartir", systemImage: "square.and.arrow.up")
                }
            }
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Borrar lista", systemImage: "trash")
                }
            }
        }
    }

    private var shareText: String {
        var lines: [String] = []
        for group in groupedItems {
            for item in group.items {
                lines.append("\(item.name) — \(formattedQuantity(item))")
            }
        }
        for item in manualItems {
            lines.append(item.name)
        }
        return lines.joined(separator: "\n")
    }

    private func formattedQuantity(_ item: SavedShoppingItem) -> String {
        let qty = item.totalQuantity
        if qty == qty.rounded() {
            return "\(Int(qty)) \(item.unit)"
        } else {
            return String(format: "%.1f %@", qty, item.unit)
        }
    }

    private func generateList() {
        guard let plan = pendingPlan else { return }
        let savedList = ShoppingListGenerator.createSavedList(from: plan)
        modelContext.insert(savedList)
        try? modelContext.save()
    }

    private func addManualItem() {
        let trimmed = newItemName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let list: SavedShoppingList
        if let existing = activeList {
            list = existing
        } else {
            list = SavedShoppingList(planName: "Manual")
            modelContext.insert(list)
            try? modelContext.save()
        }

        let maxOrder = list.items.map(\.order).max() ?? -1
        let item = SavedShoppingItem(
            name: trimmed,
            totalQuantity: 0,
            unit: "",
            category: .otros,
            isManual: true,
            order: maxOrder + 1
        )
        list.items.append(item)
        withAnimation {
            newItemName = ""
        }
    }

    private func deleteItem(_ item: SavedShoppingItem) {
        withAnimation {
            modelContext.delete(item)
        }
    }

    private func clearList() {
        guard let list = activeList else { return }
        withAnimation {
            modelContext.delete(list)
        }
    }
}
