import Foundation
import FoundationModels

// One thing you could use instead of an ingredient
struct SwapIdea: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let amount: String
    let note: String

    // How it reads in the ingredient list, like "200 ml cream"
    var listText: String { amount.isEmpty ? name : "\(amount) \(name)" }
}

// Reasons the AI can't answer, in words to show on screen
enum SwapError: LocalizedError {
    case needsNewerSystem
    case notSupported
    case turnedOff
    case stillSettingUp
    case unavailable
    case noIdeas

    var errorDescription: String? {
        switch self {
        case .needsNewerSystem: "Ingredient swaps need iOS 26 or later."
        case .notSupported: "This iPhone doesn't support Apple Intelligence, which finds the swaps."
        case .turnedOff: "Turn on Apple Intelligence in Settings to get swaps."
        case .stillSettingUp: "Apple Intelligence is still getting ready. Try again in a few minutes."
        case .unavailable: "Apple Intelligence isn't available right now. Try again later."
        case .noIdeas: "No good swap came up for this one."
        }
    }

    // Trying again can't help on a phone that will never support it
    var canRetry: Bool {
        switch self {
        case .needsNewerSystem, .notSupported: false
        default: true
        }
    }
}

// Asks the AI on the phone for swaps. Nothing is sent to the internet.
enum IngredientSwapper {
    static func ideas(for ingredient: String, in recipe: Recipe) async throws -> [SwapIdea] {
        guard #available(iOS 26.0, *) else { throw SwapError.needsNewerSystem }
        return try await askModel(for: ingredient, in: recipe)
    }

    @available(iOS 26.0, *)
    private static func askModel(for ingredient: String, in recipe: Recipe) async throws -> [SwapIdea] {
        switch SystemLanguageModel.default.availability {
        case .available: break
        case .unavailable(.deviceNotEligible): throw SwapError.notSupported
        case .unavailable(.appleIntelligenceNotEnabled): throw SwapError.turnedOff
        case .unavailable(.modelNotReady): throw SwapError.stillSettingUp
        case .unavailable: throw SwapError.unavailable
        }

        let session = LanguageModelSession(instructions: """
            You help home cooks replace an ingredient they don't have.
            Suggest common foods from an ordinary grocery store that do the same job in the dish.
            Never suggest the original ingredient, or the same food in another form or brand.
            Never suggest something the recipe already uses.
            Keep the dish's style. If the dish is vegetarian or vegan, the swap must be too.
            Do not make claims about allergies or health.
            """)

        let others = (recipe.ingredients ?? []).filter { $0 != ingredient }
        let prompt = """
            Dish: \(recipe.name)
            Category: \(recipe.category ?? "unknown")
            Other ingredients: \(others.joined(separator: ", "))
            Ingredient to replace: \(ingredient)
            """

        // Greedy means it always picks its most likely answer, so results stay steady
        let answer = try await session.respond(
            to: prompt,
            generating: SwapAnswer.self,
            options: GenerationOptions(sampling: .greedy)
        ).content

        let ideas = cleaned(answer.swaps, replacing: ingredient)
        guard !ideas.isEmpty else { throw SwapError.noIdeas }
        return ideas
    }

    // The AI can still slip up, so drop blanks, repeats and the original ingredient
    @available(iOS 26.0, *)
    private static func cleaned(_ swaps: [GeneratedSwap], replacing ingredient: String) -> [SwapIdea] {
        var seen: Set<String> = []
        return swaps.compactMap { swap in
            let name = swap.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = name.lowercased()
            guard !name.isEmpty,
                  !ingredient.lowercased().contains(key),
                  seen.insert(key).inserted else { return nil }
            return SwapIdea(
                name: name,
                amount: swap.amount.trimmingCharacters(in: .whitespacesAndNewlines),
                note: swap.note.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }
    }
}

// The shape the AI has to answer in
@available(iOS 26.0, *)
@Generable
private struct SwapAnswer {
    @Guide(description: "The best swaps, with the closest match first", .maximumCount(3))
    var swaps: [GeneratedSwap]
}

@available(iOS 26.0, *)
@Generable
private struct GeneratedSwap {
    @Guide(description: "The food to use instead, without an amount, such as: Greek yogurt")
    var name: String

    @Guide(description: "Only how much to use, such as: 200 ml. Never repeat the food's name.")
    var amount: String

    @Guide(description: "One short sentence on how the dish will taste or cook differently")
    var note: String
}
