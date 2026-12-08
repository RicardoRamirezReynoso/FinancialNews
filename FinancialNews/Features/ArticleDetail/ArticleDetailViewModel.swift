import Foundation

struct ArticleDetailViewModel {
    let article: Article

    var summary: String {
        let summary = article.displaySummary
        return summary.isEmpty ? "La fuente no proporcionó un resumen." : summary
    }
}
