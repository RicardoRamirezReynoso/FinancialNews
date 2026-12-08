import SwiftUI

struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("No se pudo actualizar", systemImage: "exclamationmark.circle")
        } description: {
            Text(message)
        } actions: {
            Button("Reintentar", action: retry)
        }
    }
}
