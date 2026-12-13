import Foundation
import Observation

/// Holds the current recipe and saves it on every change, so the app reopens where you left off.
@Observable
final class RecipeStore {
    private static let key = "currentRecipe"
    private let defaults: UserDefaults

    var recipe: Recipe {
        didSet { save() }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode(Recipe.self, from: data) {
            recipe = saved
        } else {
            recipe = .default
        }
    }

    func reset() {
        recipe = .default
    }

    private func save() {
        if let data = try? JSONEncoder().encode(recipe) {
            defaults.set(data, forKey: Self.key)
        }
    }
}
