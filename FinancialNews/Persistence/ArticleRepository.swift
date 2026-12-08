import SwiftData
import Foundation

@MainActor
struct ArticleRepository {
    let context: ModelContext

    /// Recupera la última edición local, ordenada de más reciente a más antigua.
    func cached() throws -> [Article] {
        try context.fetch(FetchDescriptor<Article>(
            predicate: #Predicate { $0.archivedAt == nil },
            sortBy: [SortDescriptor(\.published, order: .reverse), SortDescriptor(\.newsID, order: .reverse)]
        ))
    }

    /// Reconcilia la edición local con Finnhub y conserva los artículos guardados.
    func replace(with feed: [ArticleDTO]) throws {
        let existing = try context.fetch(FetchDescriptor<Article>())
        let byID = Dictionary(uniqueKeysWithValues: existing.map { ($0.newsID, $0) })
        let ids = Set(feed.map(\.id))
        var seen = Set<Int>()

        for article in existing where !ids.contains(article.newsID) {
            if article.savedAt != nil {
                article.archivedAt = article.archivedAt ?? .now
            } else {
                context.delete(article)
            }
        }

        for dto in feed where seen.insert(dto.id).inserted {
            if let article = byID[dto.id] {
                article.update(from: dto)
                article.archivedAt = nil
            } else {
                context.insert(Article(dto))
            }
        }
        try save()
    }

    /// Cambia el estado de guardado y elimina la copia local de la foto al quitar el marcador.
    func toggleSaved(_ article: Article) throws {
        article.savedAt = article.savedAt == nil ? .now : nil
        if article.savedAt == nil { article.savedPhoto = nil }
        try save()
    }

    /// Guarda la foto si el artículo conserva el mismo marcador desde que empezó la descarga.
    func savePhoto(_ data: Data, for article: Article, savedAt: Date) throws {
        guard !article.isDeleted, article.savedAt == savedAt else { return }
        article.savedPhoto = data
        try save()
    }

    /// Persiste los cambios y revierte la operación si falla el guardado.
    private func save() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
