import SwiftUI

struct CalculatorView: View {
    @Bindable var store: RecipeStore
    #if DEBUG
    @State private var showingIngredients = ScreenshotMode.sheet == "ingredients"
    @State private var showingInfo = ScreenshotMode.sheet == "info"
    #else
    @State private var showingIngredients = false
    @State private var showingInfo = false
    #endif
    @State private var confirmingReset = false

    private var recipe: Recipe { store.recipe }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    flourSection
                    ForEach(recipe.ingredients) { ingredient in
                        ingredientRow(ingredient)
                    }
                    Button {
                        showingIngredients = true
                    } label: {
                        Text("Add/Remove Ingredients")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.text)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(Theme.field, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)

                    SummaryView(recipe: recipe)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background.ignoresSafeArea())
            .foregroundStyle(Theme.text)
            .navigationTitle("Bread Calculator")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        ShareLink(item: recipe.shareText) {
                            Label("Share Recipe", systemImage: "square.and.arrow.up")
                        }
                        Button {
                            showingInfo = true
                        } label: {
                            Label("About the Math", systemImage: "info.circle")
                        }
                        Divider()
                        Button(role: .destructive) {
                            confirmingReset = true
                        } label: {
                            Label("Reset to Defaults", systemImage: "arrow.counterclockwise")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .accessibilityLabel("More")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
            .tint(Theme.accent)
            .sheet(isPresented: $showingIngredients) {
                IngredientPicker(recipe: $store.recipe)
                    .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showingInfo) {
                InfoView()
            }
            .confirmationDialog("Reset to 1000 g flour, 75% water, 2% salt and 20% leaven?",
                                isPresented: $confirmingReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { store.reset() }
            }
        }
    }

    // MARK: Flour

    private var flourSection: some View {
        VStack(spacing: 6) {
            rowHeader(title: "Flour",
                      grams: recipe.flourGrams,
                      unit: Ingredient.flourVolume) { cups in
                store.recipe.flourGrams = Recipe.round(cups * Ingredient.flourVolume.gramsPerUnit, places: 0)
            }
            HStack(spacing: 8) {
                stepButton(systemImage: "minus", label: "Decrease flour by 250 grams") {
                    store.recipe.stepFlourDown()
                }
                stepButton(systemImage: "plus", label: "Increase flour by 250 grams") {
                    store.recipe.stepFlourUp()
                }
                NumberField(value: recipe.flourGrams,
                            format: Format.grams,
                            unit: "g",
                            accessibilityLabel: "Flour in grams") { grams in
                    store.recipe.flourGrams = max(0, grams)
                }
            }
        }
    }

    private func stepButton(systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 56, height: 48)
                .background(Theme.field, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Ingredients

    private func ingredientRow(_ ingredient: Ingredient) -> some View {
        VStack(spacing: 6) {
            rowHeader(title: ingredient.name,
                      grams: recipe.grams(ingredient),
                      unit: ingredient.volume) { units in
                store.recipe.setVolume(units, for: ingredient)
            }
            HStack(spacing: 8) {
                NumberField(value: recipe.percent(ingredient),
                            format: Format.percent,
                            unit: "%",
                            accessibilityLabel: "\(ingredient.name) percent") { percent in
                    store.recipe.percents[ingredient] = max(0, percent)
                }
                NumberField(value: recipe.grams(ingredient),
                            format: Format.grams,
                            unit: "g",
                            accessibilityLabel: "\(ingredient.name) in grams") { grams in
                    store.recipe.setGrams(max(0, grams), for: ingredient)
                }
            }
        }
    }

    private func rowHeader(title: String, grams: Double, unit: VolumeUnit, onSetVolume: @escaping (Double) -> Void) -> some View {
        HStack {
            Text(title).font(.body.weight(.semibold))
            Spacer()
            VolumeChip(title: title, grams: grams, unit: unit, onSet: onSetVolume)
        }
    }
}

#Preview {
    CalculatorView(store: RecipeStore(defaults: UserDefaults(suiteName: "preview")!))
}
