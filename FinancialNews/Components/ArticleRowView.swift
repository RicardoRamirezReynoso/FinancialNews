import SwiftUI

struct ArticleRowView: View {
    let article: Article

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                if let related = article.related, !related.isEmpty {
                    Text(related).font(.caption.bold()).foregroundStyle(NewsStyle.accent)
                        .lineLimit(1)
                }
                Text("\(article.source) · \(article.published.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption).foregroundStyle(.secondary)
                Text(article.headline)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if article.photoURL != nil || article.savedPhoto != nil {
                NewsPhoto(url: article.photoURL, localData: article.savedPhoto, aspectRatio: 1.15)
                    .frame(width: 92)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
