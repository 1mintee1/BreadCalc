import SwiftUI

/// The small pill showing an approximate volume. Tap it to enter the amount by volume instead of weight.
struct VolumeChip: View {
    let title: String
    let grams: Double
    let unit: VolumeUnit
    let onSet: (Double) -> Void

    @State private var editing = false
    @State private var input = ""

    var body: some View {
        Button {
            input = Format.volumeNumber(grams: grams, unit: unit)
            editing = true
        } label: {
            Text(Format.volume(grams: grams, unit: unit))
                .font(.footnote)
                .foregroundStyle(Theme.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 2)
                .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("About \(Format.volume(grams: grams, unit: unit)). Edit by volume")
        .alert("\(title) in \(unit.promptName)", isPresented: $editing) {
            TextField(unit.promptName, text: $input)
                .keyboardType(.decimalPad)
            Button("Cancel", role: .cancel) {}
            Button("Set") {
                if let value = Format.parse(input) { onSet(value) }
            }
        } message: {
            Text("Volume measurements are approximate. Weighing is more accurate.")
        }
    }
}
