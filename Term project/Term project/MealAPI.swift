import Foundation

// Gets recipes from TheMealDB
enum MealAPI {
    static func search(_ name: String) async throws -> [Recipe] {
        try await fetch(URLQueryItem(name: "s", value: name))
    }

    static func recipes(startingWith letter: String) async throws -> [Recipe] {
        try await fetch(URLQueryItem(name: "f", value: letter))
    }

    private static func fetch(_ query: URLQueryItem) async throws -> [Recipe] {
        var components = URLComponents(string: "https://www.themealdb.com/api/json/v1/1/search.php")!
        components.queryItems = [query]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let response = try JSONDecoder().decode(MealsResponse.self, from: data)
        return (response.meals ?? []).map(\.recipe)
    }
}

// What a screen that loads recipes is showing right now
enum LoadState {
    case idle
    case loading
    case loaded([Recipe])
    case failed
}
