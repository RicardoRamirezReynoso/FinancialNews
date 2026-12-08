import SwiftUI
import SwiftData
import Kingfisher

enum NewsStyle {
    static let accent = Color(red: 0.62, green: 0.25, blue: 0.16)
    static let page = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
}

struct NewsPhoto: View {
    let url: URL?
    var localData: Data?
    var aspectRatio: CGFloat = 1.8

    var body: some View {
        Rectangle()
            .fill(.quaternary)
            .aspectRatio(aspectRatio, contentMode: .fit)
            .overlay {
                Group {
                    if let localData, let image = UIImage(data: localData) {
                        Image(uiImage: image).resizable()
                    } else {
                        KFImage(url).cancelOnDisappear(true).resizable()
                    }
                }
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

struct OfflineBadge: View {
    var body: some View {
        Label("Offline", systemImage: "checkmark.circle.fill")
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color(uiColor: .label))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.green.opacity(0.19), in: Capsule())
    }
}

struct BookmarkButton: View {
    @Environment(\.modelContext) private var context
    @State private var error: String?
    let article: Article

    var body: some View {
        Button {
            do {
                let repository = ArticleRepository(context: context)
                try repository.toggleSaved(article)
                if let savedAt = article.savedAt, let url = article.photoURL {
                    Task {
                        let processor = DownsamplingImageProcessor(size: CGSize(width: 900, height: 900))
                        guard let result = try? await KingfisherManager.shared.retrieveImage(
                            with: url, options: [.processor(processor)]
                        ), let data = result.image.jpegData(compressionQuality: 0.85) else { return }
                        try? repository.savePhoto(data, for: article, savedAt: savedAt)
                    }
                }
            } catch {
                self.error = error.localizedDescription
            }
        } label: {
            Image(systemName: article.savedAt == nil ? "bookmark" : "bookmark.fill")
                .foregroundStyle(NewsStyle.accent)
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(article.savedAt == nil ? "Guardar artículo" : "Quitar de guardados")
        .alert("No se pudo actualizar Guardados", isPresented: Binding(
            get: { error != nil }, set: { if !$0 { error = nil } }
        )) {
            Button("Aceptar", role: .cancel) {}
        } message: {
            Text(error ?? "")
        }
    }
}
