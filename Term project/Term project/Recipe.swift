import Foundation

// One recipe. Favorites are saved in this shape too, so "name", "imageURL" and
// "description" must keep these names for older saved favorites to load.
struct Recipe: Codable, Hashable, Identifiable {
    let name: String
    let imageURL: URL?
    let description: String
    var ingredients: [String]? = nil
    var category: String? = nil
    var area: String? = nil
    var mealID: String? = nil

    var id: String { mealID ?? name }

    // The instructions split into separate steps
    var steps: [String] {
        description
            .components(separatedBy: .newlines)
            .map { line in
                // Remove numbering the recipe already has, like "1. " or "STEP 2:"
                line.trimmingCharacters(in: .whitespaces)
                    .replacingOccurrences(
                        of: #"^(step\s*\d+\s*[:.\-]?|\d+\s*[.)](?=\s|$)|\d+$|[▢•]+)\s*"#,
                        with: "",
                        options: [.regularExpression, .caseInsensitive]
                    )
            }
            .filter { !$0.isEmpty }
    }
}

// What TheMealDB sends back
struct MealsResponse: Decodable {
    let meals: [Meal]? // null when nothing matches
}

struct Meal: Decodable {
    let recipe: Recipe

    // Field names are looked up as text because ingredients are numbered:
    // strIngredient1, strIngredient2 and so on, up to 20.
    private struct Key: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init(_ name: String) { stringValue = name }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { return nil }
    }

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: Key.self)

        // Returns nil for anything missing or blank, because some meals are incomplete
        func text(_ name: String) throws -> String? {
            let value = try fields.decodeIfPresent(String.self, forKey: Key(name))
            let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? nil : trimmed
        }

        var ingredients: [String] = []
        for number in 1...20 {
            guard let ingredient = try text("strIngredient\(number)") else { continue }
            if let measure = try text("strMeasure\(number)") {
                ingredients.append("\(measure) \(ingredient)")
            } else {
                ingredients.append(ingredient)
            }
        }

        recipe = Recipe(
            name: try fields.decode(String.self, forKey: Key("strMeal")),
            imageURL: try text("strMealThumb").flatMap { URL(string: $0) },
            description: try text("strInstructions") ?? "",
            ingredients: ingredients,
            category: try text("strCategory"),
            area: try text("strArea") ?? text("strCountry"),
            mealID: try fields.decode(String.self, forKey: Key("idMeal"))
        )
    }
}
