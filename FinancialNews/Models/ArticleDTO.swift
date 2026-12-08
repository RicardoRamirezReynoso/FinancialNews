import Foundation

struct ArticleDTO: Decodable {
    let id: Int
    var category: String?
    let related: String?
    let headline: String
    let datetime: TimeInterval
    let source: String
    let summary: String
    let image: String?
    let url: String
}
