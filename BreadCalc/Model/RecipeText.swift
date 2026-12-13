import Foundation

extension Recipe {
    /// A plain-text version of the recipe for sharing or pasting into notes.
    var shareText: String {
        var lines = ["Flour: \(Format.grams(flourGrams)) g (100%)"]
        for ingredient in ingredients {
            lines.append("\(ingredient.name): \(Format.grams(grams(ingredient))) g (\(Format.percent(percent(ingredient)))%)")
        }
        lines.append("")
        lines.append("Total dough: \(Format.grams(totalDoughWeight)) g")
        lines.append("Hydration: \(Format.oneDecimal(totalHydration))%")
        lines.append("")
        lines.append("Made with BreadCalc")
        return lines.joined(separator: "\n")
    }
}
