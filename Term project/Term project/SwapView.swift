import SwiftUI

// The sheet that suggests what to use instead of an ingredient
struct SwapView: View {
    let ingredient: String
    let recipe: Recipe
    let onPick: (SwapIdea) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var ideas: [SwapIdea] = []
    @State private var isFromAI = false
    @State private var problem: String?
    @State private var canRetry = true
    @State private var attempt = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Instead of \(ingredient)")
                        .font(.heading(.title2))
                    content
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Theme.background)
            .navigationTitle("Swap")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .tint(Theme.green)
        .presentationDetents([.medium, .large])
        .task(id: attempt) { await load() }
    }

    @ViewBuilder
    private var content: some View {
        if let problem {
            Text(problem)
                .foregroundStyle(.secondary)
            if canRetry {
                Button("Try again") { attempt += 1 }
                    .buttonStyle(.bordered)
            }
        } else if ideas.isEmpty {
            HStack(spacing: 12) {
                ProgressView()
                Text("Finding swaps")
                    .foregroundStyle(.secondary)
            }
        } else {
            ForEach(ideas) { idea in
                card(for: idea)
            }
            Text(isFromAI ? "AI matched this to similar foods, so use your judgment." : "These are common kitchen swaps.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("If you have a food allergy, check every ingredient yourself.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private func card(for idea: SwapIdea) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(idea.name)
                .font(.heading(.headline))
            if !idea.amount.isEmpty {
                Text("Use \(idea.amount)")
                    .font(.subheadline.weight(.semibold))
            }
            if !idea.note.isEmpty {
                Text(idea.note)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Button("Use this") {
                onPick(idea)
                dismiss()
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Use \(idea.name)")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
    }

    private func load() async {
        problem = nil
        ideas = []
        do {
            let result = try await IngredientSwapper.swaps(for: ingredient, in: recipe)
            isFromAI = result.isFromAI
            ideas = result.ideas
        } catch {
            guard !Task.isCancelled else { return }
            let swapError = error as? SwapError
            problem = swapError?.errorDescription ?? "Something went wrong finding swaps."
            canRetry = swapError?.canRetry ?? true
        }
    }
}
