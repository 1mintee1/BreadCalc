import SwiftUI

/// Dough weight, portion suggestions and hydration, written as plain sentences.
struct SummaryView: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Dough Weight").font(.headline)
                doughWeightText
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Hydration").font(.headline)
                hydrationText
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var doughWeightText: Text {
        Text(.init(Self.doughWeightMarkdown(recipe)))
    }

    private var hydrationText: Text {
        Text(.init(Self.hydrationMarkdown(recipe)))
    }

    static func doughWeightMarkdown(_ recipe: Recipe) -> String {
        var s = "Your total dough weight is **\(Format.grams(recipe.totalDoughWeight)) g**."
        let pizzas = recipe.pizzaCount
        let loaves = recipe.loafCount
        let pizzaPart = "**\(pizzas) \(pizzas == 1 ? "pizza" : "pizzas")** at **\(Format.grams(recipe.pizzaWeight)) g**\(pizzas == 1 ? "" : " each")."
        if loaves > 0 {
            s += " You could make **\(loaves) \(loaves == 1 ? "loaf" : "loaves")** at **\(Format.grams(recipe.loafWeight)) g**\(loaves == 1 ? "" : " each") or " + pizzaPart
        } else if pizzas > 0 {
            s += " You could make " + pizzaPart
        }
        return s
    }

    static func hydrationMarkdown(_ recipe: Recipe) -> String {
        let value = "**\(Format.oneDecimal(recipe.totalHydration))%**"
        return recipe.hasPreferment
            ? "Assuming a 100% hydration pre-ferment, the total hydration is \(value)."
            : "The total hydration is \(value)."
    }
}
