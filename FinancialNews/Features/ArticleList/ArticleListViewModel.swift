import Foundation
import Observation

@MainActor @Observable
final class ArticleListViewModel {
    enum State {
        case loading, empty, error(String), content([Article], notice: String?)
    }

    private(set) var state = State.loading
    private var refreshing = false
    private let service = ArticleService()

    /// Carga la última edición y mantiene la copia local si falla la actualización.
    func refresh(_ repository: ArticleRepository) async {
        guard !refreshing else { return }
        refreshing = true
        defer { refreshing = false }
        var saved: [Article] = []
        do {
            saved = try repository.cached()
            state = saved.isEmpty ? .loading : .content(saved, notice: nil)
            let feed = try await service.latest()
            try Task.checkCancellation()
            try repository.replace(with: feed)
            let articles = try repository.cached()
            state = articles.isEmpty ? .empty : .content(articles, notice: nil)
        } catch {
            guard !Task.isCancelled else { return }
            state = saved.isEmpty ? .error(error.localizedDescription)
                : .content(saved, notice: "Última edición guardada. " + error.localizedDescription)
        }
    }
}
