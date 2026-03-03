import SwiftUI

class ImageCache {
    static let shared = NSCache<NSString, UIImage>()
}

struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL?
    let content: (Image) -> Content
    let placeholder: () -> Placeholder

    @State private var loadedImage: UIImage?

    init(url: URL?, @ViewBuilder content: @escaping (Image) -> Content, @ViewBuilder placeholder: @escaping () -> Placeholder) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }

    var body: some View {
        ZStack {
            if let loadedImage {
                content(Image(uiImage: loadedImage))
            } else {
                Color.clear
                placeholder()
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    private func loadImage() async {
        guard let url else { return }

        if let cached = ImageCache.shared.object(forKey: url.absoluteString as NSString) {
            self.loadedImage = cached
            return
        }

        guard let data = try? Data(contentsOf: url),
              let uiImage = UIImage(data: data) else {
            return
        }

        ImageCache.shared.setObject(uiImage, forKey: url.absoluteString as NSString)
        self.loadedImage = uiImage
    }
}

#Preview {
    CachedAsyncImage(url: nil) { image in
        image.resizable()
    } placeholder: {
        DesignSystem.Colors.imagePlaceholder
    }
    .frame(width: 100, height: 100)
}
