import Foundation
import FoundationModels

// One thing you could use instead of an ingredient
struct SwapIdea: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let amount: String // compared with the original, like "half as much"
    let note: String
    var alsoCalled: [String] = [] // other names for the same food, like "prawn" for shrimp
    var diet = Diet.plant

    enum Diet {
        case plant
        case dairyOrEgg // also honey: fine for vegetarians, but not vegans
        case meat // also fish, and cheeses that aren't vegetarian
    }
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
        case .needsNewerSystem: "Finding a swap for this ingredient needs iOS 26 or later."
        case .notSupported: "This iPhone doesn't support Apple Intelligence, which is needed for this ingredient."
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

// Finds swaps for an ingredient. Nothing is sent to the internet.
// 1. Common ingredients are looked up in KnownSwaps.
// 2. For the rest, the AI on the phone works out what kind of food it is,
//    and FoodGroup has the swaps for that kind.
// An earlier version let the AI write its own swaps, but it gave answers
// like sugar instead of butter, so now it only sorts and never invents.
enum IngredientSwapper {
    static func swaps(for ingredient: String, in recipe: Recipe) async throws -> SwapResult {
        let known = usable(KnownSwaps.ideas(for: ingredient, in: recipe), replacing: ingredient, in: recipe)
        if !known.isEmpty { return SwapResult(ideas: known, isFromAI: false) }

        // Nothing does the job of salt or flour, so don't make the AI guess
        if KnownSwaps.hasNoSwap(ingredient) { throw SwapError.noIdeas }

        guard #available(iOS 26.0, *) else { throw SwapError.needsNewerSystem }
        let group = try await foodGroup(of: ingredient)
        let ideas = usable(group.ideas, replacing: ingredient, in: recipe)
        guard !ideas.isEmpty else { throw SwapError.noIdeas }
        return SwapResult(ideas: Array(ideas.prefix(3)), isFromAI: true)
    }

    // Drops anything already in the recipe, and anything that doesn't suit a
    // vegetarian or vegan dish
    private static func usable(_ ideas: [SwapIdea], replacing ingredient: String, in recipe: Recipe) -> [SwapIdea] {
        let inRecipe = ((recipe.ingredients ?? []) + [ingredient]).map { $0.lowercased() }

        return ideas.filter { idea in
            switch recipe.category {
            case "Vegan": if idea.diet != .plant { return false }
            case "Vegetarian": if idea.diet == .meat { return false }
            default: break
            }
            let names = ([idea.name] + idea.alsoCalled).map(singular)
            return !names.contains { name in
                inRecipe.contains { $0.contains(name) }
            }
        }
    }

    // "Carrots" becomes "carrot", so it matches both "1 carrot" and "2 carrots"
    private static func singular(_ name: String) -> String {
        let name = name.lowercased()
        if name.hasSuffix("oes") { return String(name.dropLast(2)) }
        if name.hasSuffix("s") && !name.hasSuffix("ss") { return String(name.dropLast()) }
        return name
    }

    @available(iOS 26.0, *)
    private static func foodGroup(of ingredient: String) async throws -> FoodGroup {
        switch SystemLanguageModel.default.availability {
        case .available: break
        case .unavailable(.deviceNotEligible): throw SwapError.notSupported
        case .unavailable(.appleIntelligenceNotEnabled): throw SwapError.turnedOff
        case .unavailable(.modelNotReady): throw SwapError.stillSettingUp
        case .unavailable: throw SwapError.unavailable
        }

        let session = LanguageModelSession(instructions: """
            You sort recipe ingredients into food groups.
            Ignore amounts and words like chopped, grated, fresh or large.
            Sort by what the food is, not by how the dish uses it.
            Use groundMeat for any minced or ground meat.
            Use warmSweetSpice only for spices used in desserts, like cinnamon and nutmeg.
            Use savorySpice for other spices, like cumin, turmeric, paprika and ginger.
            Use sauceOrPaste for ready-made sauces, pastes and condiments.
            Use somethingElse when no group clearly fits.
            """)

        // Greedy means it always picks its most likely answer, so results stay steady
        return try await session.respond(
            to: "Ingredient: \(ingredient)",
            generating: SortedIngredient.self,
            options: GenerationOptions(sampling: .greedy)
        ).content.group
    }
}

// The AI fills this in from top to bottom. Naming the food first makes it much
// better at picking the group: asked for the group alone, it put chicken with cheese.
@available(iOS 26.0, *)
@Generable
private struct SortedIngredient {
    @Guide(description: "The food in one or two words, without amounts, such as: chicken")
    var food: String

    @Guide(description: "The group this food belongs to")
    var group: FoodGroup
}
