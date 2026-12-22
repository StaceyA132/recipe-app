import SwiftUI

struct HomeView: View {
    @State private var searchText = ""
    @State private var state = LoadState.idle
    @State private var loadedQuery = "" // the search the results on screen belong to
    @State private var attempt = 0 // goes up when "Try again" is tapped

    private var query: String {
        searchText.trimmingCharacters(in: .whitespaces)
    }

    var body: some View {
        NavigationStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.background)
                .navigationTitle("What's cooking?")
                .searchable(text: $searchText, prompt: "Search for a meal")
                .autocorrectionDisabled()
                .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
        }
        // Runs again on every change, and cancels the search before it
        .task(id: "\(query)|\(attempt)") { await search() }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .idle:
            IdeasGrid { searchText = $0 }
        case .loading:
            ProgressView()
        case .loaded(let recipes) where recipes.isEmpty:
            ContentUnavailableView.search(text: query)
        case .loaded(let recipes):
            RecipeList(recipes: recipes)
        case .failed:
            LoadFailedView { attempt += 1 }
        }
    }

    private func search() async {
        let query = self.query
        guard !query.isEmpty else {
            state = .idle
            return
        }
        // Coming back to this screen shouldn't reload results that are already there
        if case .loaded = state, loadedQuery == query { return }

        // Keep old results on screen while typing, instead of flashing a spinner
        if case .loaded = state {} else { state = .loading }

        // Wait for a short pause in typing before asking the server
        try? await Task.sleep(for: .milliseconds(300))
        guard !Task.isCancelled else { return }

        do {
            let recipes = try await MealAPI.search(query)
            guard !Task.isCancelled else { return }
            loadedQuery = query
            state = .loaded(recipes)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }
}

// The photos shown before anything is typed. Tapping one searches for it.
private struct IdeasGrid: View {
    let onPick: (String) -> Void

    private let ideas: [(title: String, image: String, search: String)] = [
        ("Chicken", "image 1", "chicken"),
        ("Curry", "image 2", "curry"),
        ("Seafood", "image 3", "seafood"),
        ("Cake", "image 4", "cake"),
        ("Tofu", "image 5", "tofu"),
        ("Lasagna", "image 6", "lasagna")
    ]

    // Fits two columns on an iPhone, and more on a wider screen
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Pick something to start")
                    .font(.heading(.title3))
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(ideas, id: \.title) { idea in
                        Button { onPick(idea.search) } label: {
                            tile(title: idea.title, image: idea.image)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
    }

    private func tile(title: String, image: String) -> some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 120)
                .overlay {
                    Image(image)
                        .resizable()
                        .scaledToFill()
                        .accessibilityHidden(true)
                }
                .clipped()
            Text(title)
                .font(.heading(.headline))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .contentShape(RoundedRectangle(cornerRadius: 18))
    }
}
