import Foundation
import SwiftData

@Model
final class Article {
    @Attribute(.unique) var newsID: Int
    var headline: String
    var published: Date
    var source: String
    var summary: String
    var imageURL: URL?
    var originalURL: URL?
    var savedAt: Date?
    @Attribute(.externalStorage) var savedPhoto: Data?
    var archivedAt: Date?
    var category: String?
    var related: String?

    var displaySummary: String {
        summary
            .replacingOccurrences(of: #"(?i)</(?:p|div|li)>|<br\s*/?>"#, with: "\n", options: .regularExpression)
            .replacingOccurrences(of: #"</?[A-Za-z][^>]*>"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&amp;", with: "&")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var photoURL: URL? {
        guard let imageURL else { return nil }
        if let host = imageURL.host?.lowercased(),
           host == "finnhub.io" || host.hasSuffix(".finnhub.io"),
           imageURL.path.hasPrefix("/file/finnhub/logo/")
            || imageURL.path == "/file/publicdatany/hmpimage/cointelegraph.webp" {
            return nil
        }
        return imageURL
    }

    /// Crea un artículo local a partir de la respuesta de Finnhub.
    init(_ dto: ArticleDTO) {
        newsID = dto.id
        headline = dto.headline
        published = Date(timeIntervalSince1970: dto.datetime)
        source = dto.source
        summary = dto.summary
        imageURL = Self.webURL(dto.image)
        originalURL = Self.webURL(dto.url)
        category = dto.category
        related = dto.related
    }

    /// Actualiza los datos de la noticia y conserva sus datos de guardado.
    func update(from dto: ArticleDTO) {
        headline = dto.headline
        published = Date(timeIntervalSince1970: dto.datetime)
        source = dto.source
        summary = dto.summary
        imageURL = Self.webURL(dto.image)
        originalURL = Self.webURL(dto.url)
        category = dto.category
        related = dto.related
    }

    /// Acepta direcciones HTTP o HTTPS con un servidor válido.
    private static func webURL(_ value: String?) -> URL? {
        guard let value, let url = URL(string: value),
              ["http", "https"].contains(url.scheme?.lowercased() ?? ""), url.host != nil else { return nil }
        return url
    }
}
