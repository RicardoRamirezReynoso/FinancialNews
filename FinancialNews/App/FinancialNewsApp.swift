import SwiftUI
import SwiftData

@main
struct FinancialNewsApp: App {
    private let store = Result { try ModelContainer(for: Article.self) }

    var body: some Scene {
        WindowGroup {
            switch store {
            case .success(let container):
                TabView {
                    NavigationStack { ArticleListView() }
                        .tabItem { Label("Noticias", systemImage: "newspaper") }
                    NavigationStack { SavedArticlesView() }
                        .tabItem { Label("Guardados", systemImage: "bookmark") }
                }
                .tint(NewsStyle.accent)
                .modelContainer(container)
            case .failure:
                ContentUnavailableView("No se pudo abrir el archivo local",
                                       systemImage: "externaldrive.badge.exclamationmark")
            }
        }
    }
}
