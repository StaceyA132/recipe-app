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
    
    // Remove ingredients and measures properties
    // var ingredients: [String] { }
    // var measures: [String] { }
    
    enum CodingKeys: String, CodingKey {
        case idMeal, strMeal, strMealThumb, strCategory, strArea, strInstructions, strTags, strYoutube
        // Remove strIngredient1, ..., strIngredient20 and strMeasure1, ..., strMeasure20
    }
}
