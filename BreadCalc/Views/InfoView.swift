import SwiftUI

/// Short explanation of baker's percentages and the volume conversions used.
struct InfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    section("Baker's Percentages",
                            "Every ingredient is a percentage of the flour weight, not the total dough weight. 75% water with 1000 g flour means 750 g water. Change the flour and everything scales with it.")
                    section("Your Recipe Is Saved",
                            "BreadCalc remembers your last recipe. Use Share Recipe in the menu to send it to Notes, Messages or anywhere else.")
                    section("Weight vs. Volume",
                            "Volume amounts are shown for convenience, but they're approximate. A kitchen scale is much more accurate. Tap any volume to enter an amount by volume.")
                    section("Conversions Used",
                            """
                            • Flour: 125 g per cup (all-purpose)
                            • Water: 236.59 g per U.S. cup
                            • Salt: 5 g per teaspoon (kosher or sea salt; table salt is denser)
                            • Yeast: 3.5 g per teaspoon
                            • Leaven and poolish: about 200 g per cup
                            • Eggs: 50 g per large egg
                            """)
                    section("Hydration",
                            "Hydration is water (and milk) divided by flour. Leaven, poolish and starter are counted as half flour and half water.")
                }
                .padding(24)
                .frame(maxWidth: 560, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background.ignoresSafeArea())
            .foregroundStyle(Theme.text)
            .navigationTitle("About the Math")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .tint(Theme.accent)
        }
    }

    private func section(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(body)
        }
    }
}
