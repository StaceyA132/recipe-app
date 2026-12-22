import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesStore.self) private var favorites
    @State private var isConfirmingReset = false

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.background)
                .navigationTitle("Favorites")
                .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
                .toolbar {
                    if !favorites.recipes.isEmpty {
                        Button("Reset") { isConfirmingReset = true }
                    }
                }
                .alert("Remove all favorites?", isPresented: $isConfirmingReset) {
                    Button("Remove all", role: .destructive) { favorites.removeAll() }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("This can't be undone.")
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if favorites.recipes.isEmpty {
            ContentUnavailableView(
                "No favorites yet",
                systemImage: "heart",
                description: Text("Tap the heart on a recipe to save it here.")
            )
        } else {
            List(favorites.recipes) { recipe in
                NavigationLink(value: recipe) {
                    RecipeRow(recipe: recipe)
                }
                .listRowBackground(Theme.card)
                .swipeActions {
                    Button("Remove", role: .destructive) { favorites.remove(recipe) }
                }
            }
            .scrollContentBackground(.hidden)
        }
    }
}
