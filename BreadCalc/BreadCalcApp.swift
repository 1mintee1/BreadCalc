import SwiftUI

@main
struct BreadCalcApp: App {
    @State private var store = RecipeStore()

    var body: some Scene {
        WindowGroup {
            CalculatorView(store: store)
                #if DEBUG
                .onAppear { ScreenshotMode.apply(to: store) }
                #endif
        }
    }
}

#if DEBUG
/// Debug-only launch arguments used to stage App Store screenshots, e.g. `-demo pizza -sheet ingredients`.
enum ScreenshotMode {
    static var sheet: String? { UserDefaults.standard.string(forKey: "sheet") }

    static func apply(to store: RecipeStore) {
        switch UserDefaults.standard.string(forKey: "demo") {
        case "default":
            store.reset()
        case "pizza":
            store.recipe = Recipe(flourGrams: 1000,
                                  ingredients: [.water, .salt, .yeast, .oil],
                                  percents: [.water: 65, .salt: 2.5, .yeast: 0.5, .oil: 3])
        case "sandwich":
            store.recipe = Recipe(flourGrams: 750,
                                  ingredients: [.water, .milk, .salt, .yeast, .sugar, .butter],
                                  percents: [.water: 40, .milk: 25, .salt: 2, .yeast: 1.5, .sugar: 6, .butter: 8])
        default:
            break
        }
    }
}
#endif
