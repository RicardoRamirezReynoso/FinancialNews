import Foundation

struct APIClient {
    var session: URLSession = .shared

    /// Ejecuta la petición, valida la respuesta HTTP y decodifica el JSON.
    func fetch<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw APIError.http(http.statusCode) }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
