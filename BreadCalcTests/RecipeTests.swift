import Foundation
import Testing
@testable import BreadCalc

struct RecipeTests {
    @Test func defaultRecipeMatchesReference() {
        // 1000 g flour, 75% water, 2% salt, 20% leaven.
        let r = Recipe.default
        #expect(r.grams(.water) == 750)
        #expect(r.grams(.salt) == 20)
        #expect(r.grams(.leaven) == 200)
        #expect(r.totalDoughWeight == 1970)
        // Water: 750 + 100 (leaven) = 850. Flour: 1000 + 100 = 1100. 850/1100 = 77.27%.
        #expect(Recipe.round(r.totalHydration, places: 1) == 77.3)
        #expect(r.loafCount == 2)
        #expect(r.loafWeight == 985)
        #expect(r.pizzaCount == 8)
        #expect(r.pizzaWeight == 245) // 246.25 rounded to nearest 5
    }

    @Test func gramsToPercentRoundsToOneDecimal() {
        var r = Recipe.default
        r.setGrams(333, for: .water)
        #expect(r.percent(.water) == 33.3)
    }

    @Test func volumeEntryConvertsToPercent() {
        var r = Recipe.default
        r.setVolume(2, for: .salt) // 2 tsp × 5 g = 10 g → 1%
        #expect(r.percent(.salt) == 1)
    }

    @Test func flourStepsSnapToMultiplesOf250() {
        var r = Recipe.default
        r.stepFlourUp()
        #expect(r.flourGrams == 1250)
        r.flourGrams = 1100
        r.stepFlourUp()
        #expect(r.flourGrams == 1250)
        r.flourGrams = 1100
        r.stepFlourDown()
        #expect(r.flourGrams == 1000)
        r.flourGrams = 1000
        r.stepFlourDown()
        #expect(r.flourGrams == 750)
        r.flourGrams = 100
        r.stepFlourDown()
        #expect(r.flourGrams == 0)
        r.stepFlourDown()
        #expect(r.flourGrams == 0)
    }

    @Test func smallBatchesSkipLoavesAndPizzas() {
        var r = Recipe.default
        r.flourGrams = 350 // 0.7 loaves → none; 2.8 pizzas → 3
        #expect(r.loafCount == 0)
        #expect(r.pizzaCount == 3)
        r.flourGrams = 90 // 0.72 pizzas → none
        #expect(r.pizzaCount == 0)
    }

    @Test func removedIngredientsDontCountButKeepTheirValue() {
        var r = Recipe.default
        r.setEnabled(false, .leaven)
        #expect(r.grams(.leaven) == 0)
        #expect(r.totalDoughWeight == 1770)
        #expect(r.totalHydration == 75)
        r.setEnabled(true, .leaven)
        #expect(r.percent(.leaven) == 20)
    }

    @Test func waterCannotBeRemoved() {
        var r = Recipe.default
        r.setEnabled(false, .water)
        #expect(r.isEnabled(.water))
    }

    @Test func newIngredientsGetSuggestedValueInCanonicalOrder() {
        var r = Recipe.default
        r.setEnabled(true, .yeast)
        r.setEnabled(true, .milk)
        #expect(r.ingredients == [.water, .milk, .salt, .yeast, .leaven])
        #expect(r.percent(.yeast) == 1)
    }

    @Test func milkCountsTowardHydration() {
        var r = Recipe(flourGrams: 1000, ingredients: [.water, .milk], percents: [.water: 50, .milk: 20])
        #expect(r.totalHydration == 70)
        r.flourGrams = 0
        #expect(r.totalHydration == 0)
    }

    @Test func storePersistsRecipe() {
        let suite = "BreadCalcTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = RecipeStore(defaults: defaults)
        store.recipe.flourGrams = 500
        store.recipe.setEnabled(true, .yeast)

        let reopened = RecipeStore(defaults: defaults)
        #expect(reopened.recipe.flourGrams == 500)
        #expect(reopened.recipe.isEnabled(.yeast))
        reopened.reset()
        #expect(RecipeStore(defaults: defaults).recipe == .default)
    }

    @Test func volumeFormatting() {
        #expect(Format.volume(grams: 1000, unit: Ingredient.flourVolume) == "8 cups")
        #expect(Format.volume(grams: 125, unit: Ingredient.flourVolume) == "1 cup")
        #expect(Format.volume(grams: 20, unit: Ingredient.salt.volume) == "4 tsp")
    }
}
