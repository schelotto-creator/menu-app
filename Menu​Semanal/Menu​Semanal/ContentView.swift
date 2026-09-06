import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case platos = "Platos"
    case menus = "Menús"
    case planificacion = "Planificación"
    case listaCompra = "Lista de compra"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .platos:        return "fork.knife"
        case .menus:         return "calendar"
        case .planificacion: return "list.clipboard"
        case .listaCompra:   return "cart"
        }
    }
}

struct ContentView: View {
    #if os(iOS)
    var body: some View {
        TabView {
            NavigationStack {
                DishListView()
            }
            .tabItem {
                Label(AppTab.platos.rawValue, systemImage: AppTab.platos.icon)
            }

            NavigationStack {
                TemplateListView()
            }
            .tabItem {
                Label(AppTab.menus.rawValue, systemImage: AppTab.menus.icon)
            }

            NavigationStack {
                PlanningView()
            }
            .tabItem {
                Label(AppTab.planificacion.rawValue, systemImage: AppTab.planificacion.icon)
            }

            NavigationStack {
                ShoppingListView()
            }
            .tabItem {
                Label(AppTab.listaCompra.rawValue, systemImage: AppTab.listaCompra.icon)
            }
        }
    }
    #else
    @State private var selectedTab: AppTab? = .platos

    var body: some View {
        NavigationSplitView {
            List(AppTab.allCases, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .tag(tab)
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 210, max: 280)
            .navigationTitle("Menú Semanal")
        } detail: {
            switch selectedTab {
            case .platos:
                NavigationStack { DishListView() }
            case .menus:
                NavigationStack { TemplateListView() }
            case .planificacion:
                NavigationStack { PlanningView() }
            case .listaCompra:
                NavigationStack { ShoppingListView() }
            case nil:
                Text("Selecciona una sección")
            }
        }
    }
    #endif
}
