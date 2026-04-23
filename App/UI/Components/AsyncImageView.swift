import SwiftUI

struct AsyncImageView: View {
    let url: String?
    var contentMode: ContentMode = .fill
    var placeholder: AnyView = AnyView(Color.viaSurface)

    var body: some View {
        Group {
            if let urlString = url, let imageURL = URL(string: urlString) {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().aspectRatio(contentMode: contentMode)
                    case .failure:
                        placeholder
                    default:
                        Color.viaSurface.overlay(ProgressView())
                    }
                }
            } else {
                placeholder
            }
        }
    }
}
