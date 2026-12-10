import XCTest
import SwiftData
@testable import FinancialNewsCore

final class FinancialNewsTests: XCTestCase {
    /// Crea una noticia con fecha e identificador predecibles.
    private func noticia(_ id: Int, titulo: String = "Mercados") -> ArticleDTO {
        ArticleDTO(id: id, category: "general", related: nil, headline: titulo,
                   datetime: Double(id), source: "Prueba", summary: "<p>Resumen</p>",
                   image: nil, url: "https://example.org/articulo")
    }

    /// Comprueba orden, eliminación de duplicados y actualización del titular.
    @MainActor func testActualizarEdicion() throws {
        let store = try ModelContainer(for: Article.self, configurations: .init(isStoredInMemoryOnly: true))
        let repo = ArticleRepository(context: store.mainContext)
        try repo.replace(with: [noticia(1), noticia(2), noticia(1)])
        XCTAssertEqual(try repo.cached().map(\.newsID), [2, 1])
        try repo.replace(with: [noticia(1, titulo: "Actualizado")])
        XCTAssertEqual(try repo.cached().map(\.headline), ["Actualizado"])
        XCTAssertEqual(try store.mainContext.fetchCount(FetchDescriptor<Article>()), 1)
    }

    /// Verifica que el artículo guardado siga disponible al desaparecer de la edición.
    @MainActor func testGuardadoOffline() throws {
        let store = try ModelContainer(for: Article.self, configurations: .init(isStoredInMemoryOnly: true))
        let repo = ArticleRepository(context: store.mainContext)
        try repo.replace(with: [noticia(1)])
        let article = try XCTUnwrap(repo.cached().first)
        try repo.toggleSaved(article)
        let fecha = try XCTUnwrap(article.savedAt)
        let foto = Data([1, 2, 3])
        try repo.savePhoto(foto, for: article, savedAt: fecha)
        try repo.replace(with: [])
        XCTAssertTrue(try repo.cached().isEmpty)
        let copia = try XCTUnwrap(ModelContext(store).fetch(FetchDescriptor<Article>()).first)
        XCTAssertEqual(copia.displaySummary, "Resumen")
        XCTAssertEqual(copia.savedPhoto, foto)
        XCTAssertEqual(copia.savedAt, fecha)
        try repo.toggleSaved(article)
        try repo.savePhoto(foto, for: article, savedAt: fecha)
        XCTAssertNil(article.savedPhoto)
    }

    /// Comprueba la decodificación de una respuesta válida sin usar Finnhub.
    func testRespuestaValida() async throws {
        let result: [Int] = try await cliente().fetch(URLRequest(url: URL(string: "https://example.org/200")!))
        XCTAssertEqual(result, [42])
    }

    /// Comprueba que el cliente propague el límite de solicitudes HTTP.
    func testLimiteDeSolicitudes() async throws {
        do {
            let _: [Int] = try await cliente().fetch(URLRequest(url: URL(string: "https://example.org/429")!))
            XCTFail("Se esperaba un error HTTP")
        } catch APIError.http(let status) {
            XCTAssertEqual(status, 429)
        }
    }

    /// Inyecta una sesión aislada que responde con datos de prueba.
    private func cliente() -> APIClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [RespuestaSimulada.self]
        return APIClient(session: URLSession(configuration: config))
    }
}

private final class RespuestaSimulada: URLProtocol {
    /// Intercepta las solicitudes de la sesión de prueba.
    override class func canInit(with request: URLRequest) -> Bool { true }

    /// Conserva la solicitud original para identificar el escenario.
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    /// Devuelve el estado indicado en la ruta y un cuerpo JSON conocido.
    override func startLoading() {
        let url = request.url!
        let status = Int(url.lastPathComponent)!
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("[42]".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    /// La respuesta síncrona termina dentro de startLoading.
    override func stopLoading() {}
}
