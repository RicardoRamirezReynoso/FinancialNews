import SwiftUI

struct LoadingView: View {
    var body: some View {
        ProgressView("Cargando noticias…").frame(maxWidth: .infinity).padding()
    }
}
