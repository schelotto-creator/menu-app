import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct DishListView: View {
    @Query(sort: \Dish.name) private var dishes: [Dish]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddDish = false
    @State private var showingImporter = false
    @State private var importMessage = ""
    @State private var showingImportResult = false
    @State private var isImporting = false
    @State private var searchText = ""
    @State private var selectedDish: Dish?
    @State private var pendingImport: [DishImporter.ParsedDish] = []
    @State private var showingConflictAlert = false
    @State private var conflictCount = 0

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
                .readableWidth()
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
            ToolbarItem(placement: .secondaryAction) {
                Button {
                    showingImporter = true
                } label: {
                    Label("Importar", systemImage: "square.and.arrow.down")
                }
            }
        }
        .sheet(isPresented: $showingAddDish) {
            DishFormView { dish in
                selectedDish = dish
            }
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [
                .commaSeparatedText,
                .tabSeparatedText,
                .plainText,
                .init("org.openxmlformats.spreadsheetml.sheet")!
            ],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .alert("Importación", isPresented: $showingImportResult) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(importMessage)
        }
        .alert("Platos duplicados", isPresented: $showingConflictAlert) {
            Button("Reescribir") { finishImport(resolution: .overwrite) }
            Button("Duplicar") { finishImport(resolution: .duplicate) }
            Button("Saltar") { finishImport(resolution: .skip) }
            Button("Cancelar", role: .cancel) { pendingImport = [] }
        } message: {
            Text("\(conflictCount) platos ya existen. ¿Qué quieres hacer con ellos?")
        }
        .overlay {
            if isImporting {
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    VStack(spacing: 12) {
                        ProgressView()
                            .controlSize(.large)
                        Text("Importando platos...")
                            .font(.subheadline)
                    }
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .navigationDestination(item: $selectedDish) { dish in
            DishDetailView(dish: dish)
        }
    }

    private func dishRow(_ dish: Dish) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(dish.name)
                    .font(.body.weight(.medium))

                Text("\(dish.servings) rac.")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(.fill.tertiary, in: Capsule())
            }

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

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            isImporting = true
            Task.detached {
                do {
                    let parsed = try DishImporter.parseFile(url: url)
                    await MainActor.run {
                        isImporting = false
                        guard !parsed.isEmpty else {
                            importMessage = "No se encontraron platos para importar."
                            showingImportResult = true
                            return
                        }
                        let conflicts = DishImporter.conflictCount(parsed, context: modelContext)
                        pendingImport = parsed
                        if conflicts > 0 {
                            conflictCount = conflicts
                            showingConflictAlert = true
                        } else {
                            finishImport(resolution: .skip)
                        }
                    }
                } catch {
                    await MainActor.run {
                        importMessage = error.localizedDescription
                        isImporting = false
                        showingImportResult = true
                    }
                }
            }
        case .failure(let error):
            importMessage = error.localizedDescription
            showingImportResult = true
        }
    }

    private func finishImport(resolution: DishImporter.ConflictResolution) {
        let dishes = pendingImport
        pendingImport = []
        guard !dishes.isEmpty else { return }

        let result = DishImporter.insertParsedDishes(dishes, resolution: resolution, context: modelContext)
        var lines: [String] = []
        if result.created > 0 {
            lines.append("\(result.created) platos importados.")
        }
        if result.overwritten > 0 {
            lines.append("\(result.overwritten) platos reescritos.")
        }
        if result.skipped > 0 {
            lines.append("\(result.skipped) platos saltados.")
        }
        if lines.isEmpty {
            lines.append("No se importaron platos.")
        }
        importMessage = lines.joined(separator: "\n")
        showingImportResult = true
    }
}
