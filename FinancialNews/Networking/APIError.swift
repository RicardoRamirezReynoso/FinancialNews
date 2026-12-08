import Foundation

enum APIError: LocalizedError {
    case missingToken, invalidResponse, http(Int)

    var errorDescription: String? {
        switch self {
        case .missingToken: return "Configura FINNHUB_API_KEY en el esquema de Xcode."
        case .invalidResponse: return "Finnhub devolvió una respuesta inesperada."
        case .http(401), .http(403): return "Finnhub rechazó la clave de acceso."
        case .http(429): return "Se alcanzó el límite de consultas. Inténtalo más tarde."
        case .http(let status): return "Finnhub devolvió el código HTTP \(status)."
        }
    }
}
