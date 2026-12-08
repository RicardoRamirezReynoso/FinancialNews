import Foundation

enum NewsCategory: String, CaseIterable {
    case general, forex, crypto

    var title: String {
        switch self {
        case .general: "General"
        case .forex: "Forex"
        case .crypto: "Cripto"
        }
    }
}

struct ArticleService {
    var client = APIClient()

    /// Solicita en paralelo las noticias de General, Forex y Cripto.
    func latest() async throws -> [ArticleDTO] {
        guard let key = ProcessInfo.processInfo.environment[Constants.tokenVariable], !key.isEmpty else {
            throw APIError.missingToken
        }

        async let general = latest(category: .general, key: key)
        async let forex = latest(category: .forex, key: key)
        async let crypto = latest(category: .crypto, key: key)
        let (generalNews, forexNews, cryptoNews) = try await (general, forex, crypto)
        return generalNews + forexNews + cryptoNews
    }

    /// Consulta una categoría de Finnhub y la asigna a los artículos recibidos.
    private func latest(category: NewsCategory, key: String) async throws -> [ArticleDTO] {
        let url = Constants.marketNews.appending(queryItems: [URLQueryItem(name: "category", value: category.rawValue)])
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue(key, forHTTPHeaderField: "X-Finnhub-Token")
        let feed: [ArticleDTO] = try await client.fetch(request)
        return feed.map { item in
            var item = item
            item.category = category.rawValue
            return item
        }
    }
}
