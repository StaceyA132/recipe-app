import SwiftUI
import UIKit

// Shows a photo from the internet, and remembers it so scrolling back is instant
struct RemoteImage: View {
    let url: URL?

    @State private var image: UIImage?
    private static let cache = NSCache<NSURL, UIImage>()

    var body: some View {
        // The clear color sets the size, so a photo can never stretch the layout
        Color.clear
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Theme.yellow
                        Image(systemName: "fork.knife")
                            .foregroundStyle(Theme.green)
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
            .task(id: url) { await load() }
    }

    private func load() async {
        guard let url else {
            image = nil
            return
        }
        if let saved = Self.cache.object(forKey: url as NSURL) {
            image = saved
            return
        }
        image = nil
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let downloaded = UIImage(data: data),
              !Task.isCancelled else { return }
        Self.cache.setObject(downloaded, forKey: url as NSURL)
        image = downloaded
    }
}
