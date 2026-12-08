import SwiftUI
import SwiftData

struct ArticleListView: View {
    @Environment(\.modelContext) private var context
    @State private var model = ArticleListViewModel()
    @State private var category: NewsCategory?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                Text("FinancialNews")
                    .font(.largeTitle.weight(.bold))
                    .tracking(-1)
                    .accessibilityAddTraits(.isHeader)
                filters

                switch model.state {
                case .loading:
                    LoadingView()
                case .error(let message):
                    ErrorView(message: message) { Task { await refresh() } }
                case .empty:
                    emptyView
                case .content(let articles, let notice):
                    if let notice {
                        Label(notice, systemImage: "archivebox")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    feed(category.map { selected in articles.filter { $0.category == selected.rawValue } } ?? articles)
                }
            }
            .padding(16)
        }
        .background(NewsStyle.page)
        .toolbar(.hidden, for: .navigationBar)
        .refreshable { await refresh() }
        .task { await refresh() }
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip("Todas", value: nil)
                ForEach(NewsCategory.allCases, id: \.self) { value in
                    chip(value.title, value: value)
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    /// Construye un botón de filtro y resalta la categoría seleccionada.
    private func chip(_ title: String, value: NewsCategory?) -> some View {
        Button { category = value } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 15)
                .frame(minHeight: 37)
                .foregroundStyle(category == value ? Color.white : Color.primary)
                .background(category == value ? NewsStyle.accent : NewsStyle.card, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(category == value ? .isSelected : [])
    }

    /// Organiza los artículos en un titular destacado y una lista de últimas noticias.
    @ViewBuilder
    private func feed(_ articles: [Article]) -> some View {
        if let featured = articles.first(where: { $0.photoURL != nil }) ?? articles.first {
            Text("Titular destacado").font(.headline).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink {
                    ArticleDetailView(model: .init(article: featured))
                } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        if let url = featured.photoURL { NewsPhoto(url: url) }
                        VStack(alignment: .leading, spacing: 8) {
                            Text(featured.source).font(.caption.bold()).foregroundStyle(NewsStyle.accent)
                            Text(featured.headline).font(.title3.bold())
                            let summary = featured.displaySummary
                            if !summary.isEmpty {
                                Text(summary).font(.subheadline)
                                    .foregroundStyle(.secondary).lineLimit(3)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                    }
                }
                .buttonStyle(.plain)
                HStack {
                    Spacer()
                    BookmarkButton(article: featured)
                }
                .padding(.horizontal, 7)
            }
            .background(NewsStyle.card)
            .clipShape(RoundedRectangle(cornerRadius: 15))

            let latest = articles.filter { $0.newsID != featured.newsID }
            if !latest.isEmpty {
                Text("Últimas noticias").font(.headline).accessibilityAddTraits(.isHeader)
                ForEach(latest, id: \.newsID) { article in
                    VStack(alignment: .leading, spacing: 0) {
                        NavigationLink {
                            ArticleDetailView(model: .init(article: article))
                        } label: {
                            ArticleRowView(article: article)
                        }
                        .buttonStyle(.plain)
                        HStack {
                            Spacer()
                            BookmarkButton(article: article)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                    .background(NewsStyle.card, in: RoundedRectangle(cornerRadius: 14))
                }
            }
        } else {
            emptyView
        }
    }

    private var emptyView: some View {
        ContentUnavailableView("Sin noticias", systemImage: "newspaper",
                               description: Text("Desliza hacia abajo para actualizar."))
    }

    /// Actualiza el listado con el repositorio del contexto SwiftData de la vista.
    private func refresh() async {
        await model.refresh(ArticleRepository(context: context))
    }
}
