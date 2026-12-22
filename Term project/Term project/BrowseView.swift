import SwiftUI

// A grid of letters. Tapping one shows the meals that start with it.
struct BrowseView: View {
    private let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".map { String($0) }
    private let columns = [GridItem(.adaptive(minimum: 72), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(letters, id: \.self) { letter in
                        NavigationLink(value: letter) {
                            Text(letter)
                                .font(.heading(.title))
                                .foregroundStyle(Theme.green)
                                .frame(maxWidth: .infinity, minHeight: 72)
                                .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
                        }
                        .accessibilityLabel("Meals starting with \(letter)")
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("A to Z")
            .navigationDestination(for: String.self) { LetterView(letter: $0) }
            .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
        }
    }
}

struct LetterView: View {
    let letter: String

    @State private var state = LoadState.loading
    @State private var attempt = 0

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Meals with \(letter)")
            .task(id: attempt) { await load() }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .idle, .loading:
            ProgressView()
        case .loaded(let recipes) where recipes.isEmpty:
            ContentUnavailableView(
                "No meals start with \(letter)",
                systemImage: "fork.knife",
                description: Text("Try another letter.")
            )
        case .loaded(let recipes):
            RecipeList(recipes: recipes)
        case .failed:
            LoadFailedView { attempt += 1 }
        }
    }

    private func load() async {
        // Coming back from a recipe shouldn't load the list again
        if case .loaded = state { return }
        state = .loading
        do {
            state = .loaded(try await MealAPI.recipes(startingWith: letter))
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}
