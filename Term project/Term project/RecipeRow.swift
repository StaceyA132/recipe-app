import SwiftUI

// One recipe in a list: photo, name, and where it's from
struct RecipeRow: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: 14) {
            RemoteImage(url: recipe.imageURL)
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                if !details.isEmpty {
                    Text(details)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var details: String {
        [recipe.area, recipe.category].compactMap { $0 }.joined(separator: ", ")
    }
}

// The list used for search results and for each letter
struct RecipeList: View {
    let recipes: [Recipe]

    var body: some View {
        List(recipes) { recipe in
            NavigationLink(value: recipe) {
                RecipeRow(recipe: recipe)
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
    }
}

// Shown when recipes can't be loaded
struct LoadFailedView: View {
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Couldn't load recipes", systemImage: "wifi.slash")
        } description: {
            Text("Check your internet connection.")
        } actions: {
            Button("Try again", action: retry)
                .buttonStyle(.bordered)
        }
    }
}
