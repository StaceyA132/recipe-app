import Foundation
import FoundationModels

// One thing you could use instead of an ingredient
struct SwapIdea: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let amount: String // compared with the original, like "half as much"
    let note: String
}

struct SwapResult {
    let ideas: [SwapIdea]
    let isFromAI: Bool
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

    // Trying again only helps when something could change
    var canRetry: Bool {
        switch self {
        case .needsNewerSystem, .notSupported, .noIdeas: false
        default: true
        }
    }
}

// Finds swaps from the known list first, then from the AI on the phone.
// Nothing is sent to the internet.
enum IngredientSwapper {
    static func swaps(for ingredient: String, in recipe: Recipe) async throws -> SwapResult {
        let known = usable(KnownSwaps.ideas(for: ingredient, in: recipe), replacing: ingredient, in: recipe)
        if !known.isEmpty { return SwapResult(ideas: known, isFromAI: false) }

        guard #available(iOS 26.0, *) else { throw SwapError.needsNewerSystem }
        let ideas = usable(try await askModel(for: ingredient, in: recipe), replacing: ingredient, in: recipe)
        guard !ideas.isEmpty else { throw SwapError.noIdeas }
        return SwapResult(ideas: Array(ideas.prefix(3)), isFromAI: true)
    }

    // The AI doesn't always follow its instructions, so the code checks every idea.
    // It drops blanks, repeats, vague answers, and anything already in the recipe.
    private static func usable(_ ideas: [SwapIdea], replacing ingredient: String, in recipe: Recipe) -> [SwapIdea] {
        let inRecipe = ((recipe.ingredients ?? []) + [ingredient]).map { $0.lowercased() }
        let vagueWords = ["substitute", "alternative", "replacement"]
        var seen: Set<String> = []

        return ideas.filter { idea in
            var key = idea.name.lowercased()
            if key.hasSuffix("s") { key.removeLast() } // so "onions" also matches "onion"
            guard !key.isEmpty, seen.insert(key).inserted else { return false }
            if vagueWords.contains(where: { key.contains($0) }) { return false }
            return !inRecipe.contains { $0.contains(key) }
        }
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
            First decide what job the ingredient does in this dish, such as fat, protein, thickener, sourness or heat.
            Then suggest specific foods that do that same job. A sweetener can't replace a fat.
            Suggest foods from an ordinary grocery store, and name a real food, never "a substitute".
            Never suggest the original ingredient or anything the recipe already uses.
            If the ingredient is meat or fish and the dish isn't vegetarian or vegan, suggest other meat or fish first.
            If the dish is vegetarian or vegan, the swap must be too.
            Do not make claims about allergies or health.
            """)

        let others = (recipe.ingredients ?? []).filter { $0 != ingredient }
        let prompt = """
            Dish: \(recipe.name)
            Category: \(recipe.category ?? "unknown")
            Already in the recipe: \(others.joined(separator: ", "))
            Ingredient to replace: \(ingredient)
            """

        // Greedy means it always picks its most likely answer, so results stay steady
        let answer = try await session.respond(
            to: prompt,
            generating: SwapAnswer.self,
            options: GenerationOptions(sampling: .greedy)
        ).content

        return answer.swaps.map { swap in
            SwapIdea(
                name: swap.name.trimmingCharacters(in: .whitespacesAndNewlines),
                amount: swap.amount.text,
                note: swap.note.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }
    }
}

// The shape the AI has to answer in. It fills in the fields from top to bottom,
// so naming the ingredient's job first helps it pick better swaps.
@available(iOS 26.0, *)
@Generable
private struct SwapAnswer {
    @Guide(description: "The job the original ingredient does in this dish, in a few words")
    var job: String

    @Guide(description: "Foods that do the same job, with the closest match first", .maximumCount(5))
    var swaps: [GeneratedSwap]
}

@available(iOS 26.0, *)
@Generable
private struct GeneratedSwap {
    @Guide(description: "One specific food, without an amount, such as: Greek yogurt")
    var name: String

    @Guide(description: "How much to use compared with the original ingredient")
    var amount: RelativeAmount

    @Guide(description: "One short sentence on how this food changes the taste or texture")
    var note: String
}

// The AI is bad at arithmetic, so it picks from these instead of writing its own amounts
@available(iOS 26.0, *)
@Generable
private enum RelativeAmount {
    case sameAmount
    case halfAsMuch
    case twiceAsMuch
    case addToTaste

    var text: String {
        switch self {
        case .sameAmount: "the same amount"
        case .halfAsMuch: "half as much"
        case .twiceAsMuch: "twice as much"
        case .addToTaste: "a little at a time, to taste"
        }
    }
}
