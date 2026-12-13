import Foundation

/// A bread recipe expressed in baker's percentages: every ingredient is a percentage of the flour weight.
struct Recipe: Codable, Equatable {
    var flourGrams: Double
    /// Ingredients currently shown, in display order.
    var ingredients: [Ingredient]
    /// Baker's percentage for each ingredient. Kept for removed ingredients too, so re-adding restores the value.
    var percents: [Ingredient: Double]

    static let `default` = Recipe(
        flourGrams: 1000,
        ingredients: [.water, .salt, .leaven],
        percents: [.water: 75, .salt: 2, .leaven: 20]
    )

    static let flourStep: Double = 250
    static let standardLoafFlour: Double = 500
    static let standardPizzaFlour: Double = 125
    static let minimumFactorOfStandard = 0.8

    // MARK: Amounts

    func percent(_ ingredient: Ingredient) -> Double {
        percents[ingredient] ?? 0
    }

    func grams(_ ingredient: Ingredient) -> Double {
        guard ingredients.contains(ingredient) else { return 0 }
        return percent(ingredient) / 100 * flourGrams
    }

    /// Sets an ingredient by weight, storing it as a percentage rounded to 0.1%.
    mutating func setGrams(_ grams: Double, for ingredient: Ingredient) {
        guard flourGrams > 0 else { return }
        percents[ingredient] = Self.round(grams / flourGrams * 100, places: 1)
    }

    /// Sets an ingredient by volume (cups, tsp…), storing it as a percentage rounded to 0.01%.
    mutating func setVolume(_ units: Double, for ingredient: Ingredient) {
        guard flourGrams > 0 else { return }
        percents[ingredient] = Self.round(units * ingredient.volume.gramsPerUnit / flourGrams * 100, places: 2)
    }

    // MARK: Adding and removing

    func isEnabled(_ ingredient: Ingredient) -> Bool {
        ingredients.contains(ingredient)
    }

    mutating func setEnabled(_ enabled: Bool, _ ingredient: Ingredient) {
        if enabled {
            guard !ingredients.contains(ingredient) else { return }
            if (percents[ingredient] ?? 0) == 0 {
                percents[ingredient] = ingredient.suggestedPercent
            }
            // Keep the canonical order so the list doesn't jump around.
            ingredients.append(ingredient)
            ingredients.sort { Ingredient.allCases.firstIndex(of: $0)! < Ingredient.allCases.firstIndex(of: $1)! }
        } else {
            guard !ingredient.isRequired else { return }
            ingredients.removeAll { $0 == ingredient }
        }
    }

    // MARK: Scaling

    /// Moves the flour to the next multiple of 250 g up.
    mutating func stepFlourUp() {
        flourGrams = (flourGrams / Self.flourStep).rounded(.down) * Self.flourStep + Self.flourStep
    }

    /// Moves the flour to the next multiple of 250 g down, never below zero.
    mutating func stepFlourDown() {
        let next = (flourGrams / Self.flourStep).rounded(.up) * Self.flourStep - Self.flourStep
        flourGrams = max(0, next)
    }

    // MARK: Totals

    var totalDoughWeight: Double {
        flourGrams + ingredients.reduce(0) { $0 + grams($1) }
    }

    /// Total hydration, counting milk as water and pre-ferments as half flour, half water.
    var totalHydration: Double {
        var water = 0.0
        var flour = flourGrams
        for ingredient in ingredients {
            let g = grams(ingredient)
            if ingredient.isLiquid {
                water += g
            } else if ingredient.isPreferment {
                water += g / 2
                flour += g / 2
            }
        }
        guard flour > 0 else { return 0 }
        return water / flour * 100
    }

    var hasPreferment: Bool {
        ingredients.contains { $0.isPreferment }
    }

    /// How many standard loaves (500 g flour each) this makes, or 0 if it's under 80% of one.
    var loafCount: Int { Self.count(flourGrams, per: Self.standardLoafFlour) }

    /// How many standard pizzas (125 g flour each) this makes, or 0 if it's under 80% of one.
    var pizzaCount: Int { Self.count(flourGrams, per: Self.standardPizzaFlour) }

    /// Dough weight per loaf, rounded to the nearest 5 g.
    var loafWeight: Double { Self.portion(totalDoughWeight, count: loafCount) }

    /// Dough weight per pizza, rounded to the nearest 5 g.
    var pizzaWeight: Double { Self.portion(totalDoughWeight, count: pizzaCount) }

    // MARK: Helpers

    private static func count(_ flour: Double, per standard: Double) -> Int {
        let factor = flour / standard
        guard factor >= minimumFactorOfStandard else { return 0 }
        return Int(factor.rounded())
    }

    private static func portion(_ total: Double, count: Int) -> Double {
        guard count > 0 else { return 0 }
        return (total / Double(count) / 5).rounded() * 5
    }

    static func round(_ value: Double, places: Int) -> Double {
        let factor = pow(10, Double(places))
        return (value * factor).rounded() / factor
    }
}
