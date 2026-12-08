import SwiftUI

struct ArticleDetailView: View {
    let model: ArticleDetailViewModel

    private var article: Article { model.article }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                HStack {
                    if let related = article.related, !related.isEmpty {
                        Text(related).lineLimit(1)
                    }
                    if let category = article.category.flatMap(NewsCategory.init(rawValue:)) {
                        Text(category.title).foregroundStyle(NewsStyle.accent)
                    }
                    Spacer()
                    if article.savedAt != nil { OfflineBadge() }
                }
                .font(.caption.bold())

                Text(article.headline)
                    .font(.largeTitle.weight(.bold))
                    .tracking(-0.6)
                    .accessibilityAddTraits(.isHeader)

                Text("\(article.source) · \(article.published.formatted(date: .abbreviated, time: .shortened))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if article.photoURL != nil || article.savedPhoto != nil {
                    NewsPhoto(url: article.photoURL, localData: article.savedPhoto, aspectRatio: 1.65)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                }

                Text(model.summary)
                    .font(.body)
                    .lineSpacing(5)

                if let url = article.originalURL {
                    Link(destination: url) {
                        Label("Leer en la fuente", systemImage: "arrow.up.right")
                    }
                    .buttonStyle(.bordered)
                }
            }
            .frame(maxWidth: 680, alignment: .leading)
            .padding(16)
            .frame(maxWidth: .infinity)
        }
        .background(NewsStyle.page)
        .navigationTitle("Noticia")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                BookmarkButton(article: article)
                if let url = article.originalURL {
                    ShareLink(item: url)
                }
            }
        }
    }
}
