import Foundation

enum Format {
    /// Whole grams with thousands separators, e.g. "1,520".
    static func grams(_ value: Double) -> String {
        value.rounded().formatted(.number.precision(.fractionLength(0)))
    }

    /// A percentage without trailing zeros, e.g. "75", "2.5", "0.25".
    static func percent(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never))
    }

    /// One decimal place at most, e.g. "72.5".
    static func oneDecimal(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }

    /// Approximate kitchen volume, e.g. "3.17 cups" or "4 tsp".
    static func volume(grams: Double, unit: VolumeUnit) -> String {
        let amount = Recipe.round(grams / unit.gramsPerUnit, places: 2)
        let name = (amount > 0 && amount <= 1) ? unit.singular : unit.plural
        return "\(amount.formatted(.number.precision(.fractionLength(0...2)))) \(name)"
    }

    /// The plain number for a volume, used to prefill the edit prompt.
    static func volumeNumber(grams: Double, unit: VolumeUnit) -> String {
        Recipe.round(grams / unit.gramsPerUnit, places: 2)
            .formatted(.number.precision(.fractionLength(0...2)).grouping(.never))
    }

    /// Parses user input, accepting either "." or the locale's decimal separator.
    static func parse(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty { return nil }
        if let value = Double(trimmed) { return value }
        let separator = Locale.current.decimalSeparator ?? "."
        return Double(trimmed.replacingOccurrences(of: separator, with: "."))
    }
}
