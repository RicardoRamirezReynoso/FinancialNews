import SwiftUI
import SwiftData

struct SavedArticlesView: View {
    @Query(filter: #Predicate<Article> { $0.savedAt != nil }, sort: \Article.savedAt, order: .reverse)
    private var articles: [Article]
    @State private var search = ""

    private var results: [Article] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return articles }
        return articles.filter {
            $0.headline.localizedStandardContains(query)
                || $0.source.localizedStandardContains(query)
                || ($0.related?.localizedStandardContains(query) ?? false)
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Guardados").font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                        Text("\(articles.count) disponibles sin conexión")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "bookmark").font(.title2).foregroundStyle(.blue)
                        .accessibilityHidden(true)
                }

                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField("Buscar por titular o ticker…", text: $search)
                        .submitLabel(.search)
                    if !search.isEmpty {
                        Button("Borrar búsqueda", systemImage: "xmark.circle.fill") { search = "" }
                            .labelStyle(.iconOnly)
                    }
                }
                .padding(12)
                .background(NewsStyle.card, in: RoundedRectangle(cornerRadius: 12))

                if articles.isEmpty {
                    ContentUnavailableView("Aún no tienes guardados", systemImage: "bookmark",
                                           description: Text("Guarda una noticia para leer su resumen sin conexión."))
                } else if results.isEmpty {
                    ContentUnavailableView.search(text: search)
                } else {
                    ForEach(results, id: \.newsID) { article in
                        VStack(alignment: .leading, spacing: 2) {
                            NavigationLink {
                                ArticleDetailView(model: .init(article: article))
                            } label: {
                                ArticleRowView(article: article)
                            }
                            .buttonStyle(.plain)
                            HStack {
                                OfflineBadge()
                                Spacer()
                                BookmarkButton(article: article)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 9)
                        .background(NewsStyle.card, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(NewsStyle.page)
        .toolbar(.hidden, for: .navigationBar)
    }
}
