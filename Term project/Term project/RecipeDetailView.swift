import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe

    @Environment(FavoritesStore.self) private var favorites
    @State private var checked: Set<Int> = [] // ingredients that are ticked off
    @State private var swaps: [Int: SwapIdea] = [:] // swaps picked while cooking, not saved
    @State private var swapping: IngredientToSwap?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                RemoteImage(url: recipe.imageURL)
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                VStack(alignment: .leading, spacing: 10) {
                    Text(recipe.name)
                        .font(.heading(.largeTitle))
                    HStack {
                        ForEach([recipe.area, recipe.category].compactMap { $0 }, id: \.self) { tag in
                            Text(tag)
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Theme.yellow, in: Capsule())
                        }
                    }
                }

                if let ingredients = recipe.ingredients, !ingredients.isEmpty {
                    ingredientList(ingredients)
                }
                instructions
            }
            .padding()
            .frame(maxWidth: 700) // keeps lines readable on an iPad
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button { favorites.toggle(recipe) } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
            }
            .tint(Theme.tomato)
            .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
        }
        .sensoryFeedback(.selection, trigger: isFavorite)
        .sheet(item: $swapping) { item in
            SwapView(ingredient: item.name, recipe: recipe) { idea in
                swaps[item.id] = idea
                checked.remove(item.id)
            }
        }
    }

    private var isFavorite: Bool { favorites.contains(recipe) }

    private func ingredientList(_ ingredients: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ingredients")
                .font(.heading(.title2))
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(ingredients.enumerated()), id: \.offset) { index, ingredient in
                    HStack(spacing: 4) {
                        tickButton(index: index, ingredient: ingredient)
                        swapButton(index: index, ingredient: ingredient)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
        }
    }

    private func tickButton(index: Int, ingredient: String) -> some View {
        let isChecked = checked.contains(index)
        return Button {
            if isChecked { checked.remove(index) } else { checked.insert(index) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(Theme.green)
                VStack(alignment: .leading, spacing: 2) {
                    Text(swaps[index]?.name ?? ingredient)
                        .strikethrough(isChecked)
                        .foregroundStyle(isChecked ? .secondary : .primary)
                    if let swap = swaps[index] {
                        Text("Instead of \(ingredient). Use \(swap.amount).")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 4)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChecked ? .isSelected : [])
    }

    // Opens the swap ideas, or puts the original back if it's already swapped
    private func swapButton(index: Int, ingredient: String) -> some View {
        let isSwapped = swaps[index] != nil
        return Button {
            if isSwapped {
                swaps[index] = nil
                checked.remove(index)
            } else {
                swapping = IngredientToSwap(id: index, name: ingredient)
            }
        } label: {
            Image(systemName: isSwapped ? "arrow.uturn.backward" : "arrow.left.arrow.right")
                .font(.subheadline)
                .foregroundStyle(Theme.green)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isSwapped ? "Put back \(ingredient)" : "Swap \(ingredient)")
    }

    private var instructions: some View {
        let steps = recipe.steps
        return VStack(alignment: .leading, spacing: 16) {
            Text("Instructions")
                .font(.heading(.title2))
            if steps.isEmpty {
                Text("This recipe doesn't have instructions.")
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    if steps.count > 1 {
                        Text("\(index + 1)")
                            .font(.heading(.title3))
                            .foregroundStyle(Theme.green)
                            .frame(minWidth: 26, alignment: .leading)
                    }
                    Text(step)
                        .lineSpacing(4)
                }
            }
        }
    }
}

// Which ingredient the swap sheet is open for. The id is its place in the list.
private struct IngredientToSwap: Identifiable {
    let id: Int
    let name: String
}
