import SwiftUI

/// Sheet for choosing which ingredients appear in the calculator.
struct IngredientPicker: View {
    @Binding var recipe: Recipe
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Flour", isOn: .constant(true)).disabled(true)
                    ForEach(Ingredient.allCases) { ingredient in
                        Toggle(ingredient.name, isOn: Binding(
                            get: { recipe.isEnabled(ingredient) },
                            set: { recipe.setEnabled($0, ingredient) }
                        ))
                        .disabled(ingredient.isRequired)
                    }
                } footer: {
                    Text("Flour and water are always included.")
                }
            }
            .tint(Theme.accent)
            .navigationTitle("Ingredients")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
