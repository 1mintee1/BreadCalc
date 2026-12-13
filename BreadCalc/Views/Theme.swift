import SwiftUI
import UIKit

/// Warm, flour-and-crust palette with light and dark variants.
enum Theme {
    static let background = dynamic(light: 0xF7F5EE, dark: 0x1C1A16)
    static let field = dynamic(light: 0xFFFFFF, dark: 0x2A2722)
    static let border = dynamic(light: 0xE3DFD2, dark: 0x3D3930)
    static let text = dynamic(light: 0x33301F, dark: 0xF1ECDD)
    static let secondary = dynamic(light: 0x9C9880, dark: 0x9C9784)
    static let accent = dynamic(light: 0xC8551B, dark: 0xE8783F)

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// The rounded white box that wraps every input.
struct FieldBox<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: 0) { content }
            .frame(minHeight: 48)
            .background(Theme.field, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
    }
}
