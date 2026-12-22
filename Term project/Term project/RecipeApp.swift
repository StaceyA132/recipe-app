import SwiftUI

@main
struct RecipeApp: App {
    @State private var favorites = FavoritesStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                HomeView()
                    .tabItem { Label("Search", systemImage: "magnifyingglass") }
                BrowseView()
                    .tabItem { Label("A to Z", systemImage: "textformat") }
                FavoritesView()
                    .tabItem { Label("Favorites", systemImage: "heart") }
            }
            .tint(Theme.green)
            .environment(favorites)
        }
    }
}
