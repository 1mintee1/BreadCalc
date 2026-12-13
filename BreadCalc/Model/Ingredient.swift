import Foundation

/// A volume unit used to show an approximate kitchen measurement next to a weight.
struct VolumeUnit: Equatable {
    let gramsPerUnit: Double
    let singular: String
    let plural: String
    /// Name used when asking the user to type a volume, e.g. "Cups".
    let promptName: String
}

/// Every ingredient besides flour. Amounts are baker's percentages of the flour weight.
enum Ingredient: String, CaseIterable, Codable, Identifiable {
    case water, milk, salt, yeast, bakingPowder, leaven, poolish, starter, oil, sugar, butter, eggs, honey

    var id: String { rawValue }

    var name: String {
        switch self {
        case .water: "Water"
        case .milk: "Milk"
        case .salt: "Salt"
        case .yeast: "Yeast"
        case .bakingPowder: "Baking Powder"
        case .leaven: "Leaven"
        case .poolish: "Poolish"
        case .starter: "Starter"
        case .oil: "Oil"
        case .sugar: "Sugar"
        case .butter: "Butter"
        case .eggs: "Eggs"
        case .honey: "Honey"
        }
    }

    /// Water can't be removed: every bread has it.
    var isRequired: Bool { self == .water }

    /// Pre-ferments are assumed to be 100% hydration (half flour, half water).
    var isPreferment: Bool { [.leaven, .poolish, .starter].contains(self) }

    /// Liquids that count toward hydration in full.
    var isLiquid: Bool { [.water, .milk].contains(self) }

    var volume: VolumeUnit {
        switch self {
        case .water: VolumeUnit(gramsPerUnit: 236.59, singular: "cup", plural: "cups", promptName: "Cups")
        case .milk: VolumeUnit(gramsPerUnit: 243.69, singular: "cup", plural: "cups", promptName: "Cups")
        case .salt: VolumeUnit(gramsPerUnit: 5, singular: "tsp", plural: "tsp", promptName: "Teaspoons")
        case .yeast: VolumeUnit(gramsPerUnit: 3.5, singular: "tsp", plural: "tsp", promptName: "Teaspoons")
        case .bakingPowder: VolumeUnit(gramsPerUnit: 4, singular: "tsp", plural: "tsp", promptName: "Teaspoons")
        case .leaven: VolumeUnit(gramsPerUnit: 200, singular: "cup", plural: "cups", promptName: "Cups")
        case .poolish: VolumeUnit(gramsPerUnit: 200, singular: "cup", plural: "cups", promptName: "Cups")
        case .starter: VolumeUnit(gramsPerUnit: 50, singular: "tbsp", plural: "tbsp", promptName: "Tablespoons")
        case .oil: VolumeUnit(gramsPerUnit: 13.725, singular: "tbsp", plural: "tbsp", promptName: "Tablespoons")
        case .sugar: VolumeUnit(gramsPerUnit: 200, singular: "cup", plural: "cups", promptName: "Cups")
        case .butter: VolumeUnit(gramsPerUnit: 14.125, singular: "tbsp", plural: "tbsp", promptName: "Tablespoons")
        case .eggs: VolumeUnit(gramsPerUnit: 50, singular: "large egg", plural: "large eggs", promptName: "Large Eggs")
        case .honey: VolumeUnit(gramsPerUnit: 340, singular: "cup", plural: "cups", promptName: "Cups")
        }
    }

    /// A sensible starting percentage when the ingredient is first added.
    var suggestedPercent: Double {
        switch self {
        case .water: 75
        case .milk: 20
        case .salt: 2
        case .yeast: 1
        case .bakingPowder: 2
        case .leaven: 20
        case .poolish: 30
        case .starter: 10
        case .oil: 3
        case .sugar: 5
        case .butter: 10
        case .eggs: 10
        case .honey: 5
        }
    }

    static let flourVolume = VolumeUnit(gramsPerUnit: 125, singular: "cup", plural: "cups", promptName: "Cups")
}
