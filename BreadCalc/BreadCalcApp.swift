import SwiftUI

@main
struct BreadCalcApp: App {
    @State private var store = RecipeStore()

    var body: some Scene {
        WindowGroup {
            CalculatorView(store: store)
        }
    }
}
