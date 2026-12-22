import Foundation
import Observation

// Keeps the favorites, and saves them on the phone every time they change
@Observable
final class FavoritesStore {
    private(set) var recipes: [Recipe] = []

    private let key = "favorites"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Recipe].self, from: data) {
            recipes = saved
        }
    }

    func contains(_ recipe: Recipe) -> Bool {
        recipes.contains { $0.name == recipe.name }
    }

    func toggle(_ recipe: Recipe) {
        if contains(recipe) {
            remove(recipe)
        } else {
            recipes.append(recipe)
            save()
        }
    }

    func remove(_ recipe: Recipe) {
        recipes.removeAll { $0.name == recipe.name }
        save()
    }

    func removeAll() {
        recipes = []
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(recipes) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
