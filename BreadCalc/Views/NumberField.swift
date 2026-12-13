import SwiftUI

/// A numeric text field that shows `value` formatted when idle, and lets the user type freely while focused.
/// Each keystroke that parses to a number is reported through `onChange`.
struct NumberField: View {
    let value: Double
    let format: (Double) -> String
    let unit: String
    var accessibilityLabel: String
    let onChange: (Double) -> Void

    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        FieldBox {
            TextField("0", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.body.weight(.medium).monospacedDigit())
                .foregroundStyle(Theme.text)
                .focused($focused)
                .padding(.leading, 12)
                .accessibilityLabel(accessibilityLabel)
                .onChange(of: text) { _, newText in
                    guard focused, let number = Format.parse(newText) else { return }
                    onChange(number)
                }
            Text(unit)
                .foregroundStyle(Theme.secondary)
                .padding(.leading, 4)
                .padding(.trailing, 12)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
        .onAppear { text = format(value) }
        .onChange(of: value) { _, newValue in
            if !focused { text = format(newValue) }
        }
        .onChange(of: focused) { _, isFocused in
            if isFocused {
                // Select-all behaviour: start fresh so typing replaces the value.
                DispatchQueue.main.async {
                    UIApplication.shared.sendAction(#selector(UIResponder.selectAll(_:)), to: nil, from: nil, for: nil)
                }
            } else {
                text = format(value)
            }
        }
    }
}
