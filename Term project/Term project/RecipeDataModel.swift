//
//  RecipeList.swift
//  Term project
//
//  Created by Stacey A on 4/25/24.
//

import Foundation

struct RecipesData: Decodable {
    // The API sends null here when nothing matches, so this has to be optional
    let meals: [Meal]?
}

struct FavoriteMeal: Codable {
    let name: String
    let imageURL: URL?
    let description: String
    let ingredients: [String]? // optional so favorites saved before this was added still load
}


struct Meal: Decodable {
    let idMeal: String
    let strMeal: String
    // The API leaves some of these empty for some meals. If they were not optional,
    // one incomplete meal would make the whole list fail to load.
    let strMealThumb: String?
    let strCategory: String?
    let strArea: String?
    let strInstructions: String?
    let strTags: String?
    let strYoutube: String?
    
    let ingredients: [String] // for example "3 cloves garlic"
    
    enum CodingKeys: String, CodingKey {
        case idMeal, strMeal, strMealThumb, strCategory, strArea, strInstructions, strTags, strYoutube
    }
    
    // Lets us look up numbered names like "strIngredient1" by building them as text
    private struct NumberedKey: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init(_ name: String) { stringValue = name }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { return nil }
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        idMeal = try container.decode(String.self, forKey: .idMeal)
        strMeal = try container.decode(String.self, forKey: .strMeal)
        strMealThumb = try container.decodeIfPresent(String.self, forKey: .strMealThumb)
        strCategory = try container.decodeIfPresent(String.self, forKey: .strCategory)
        strArea = try container.decodeIfPresent(String.self, forKey: .strArea)
        strInstructions = try container.decodeIfPresent(String.self, forKey: .strInstructions)
        strTags = try container.decodeIfPresent(String.self, forKey: .strTags)
        strYoutube = try container.decodeIfPresent(String.self, forKey: .strYoutube)
        
        // The API has 20 numbered slots for ingredients, and the unused ones are empty
        let numbered = try decoder.container(keyedBy: NumberedKey.self)
        var found: [String] = []
        for number in 1...20 {
            let name = try numbered.decodeIfPresent(String.self, forKey: NumberedKey("strIngredient\(number)")) ?? ""
            let measure = try numbered.decodeIfPresent(String.self, forKey: NumberedKey("strMeasure\(number)")) ?? ""
            let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedName.isEmpty { continue }
            let line = measure.trimmingCharacters(in: .whitespacesAndNewlines) + " " + trimmedName
            found.append(line.trimmingCharacters(in: .whitespaces))
        }
        ingredients = found
    }
}
