import SwiftUI

enum ViaColor {
    static let primary = Color("ViaPrimary")
    static let background = Color("ViaBackground")
    static let surface = Color("ViaSurface")
    static let text = Color("ViaText")
    static let textSecondary = Color("ViaTextSecondary")
    static let accent = Color("ViaAccent")
}

extension Color {
    static let viaPrimary = Color(red: 0.18, green: 0.55, blue: 0.96)
    static let viaAccent = Color(red: 1.0, green: 0.42, blue: 0.30)
    static let viaBackground = Color(red: 0.06, green: 0.06, blue: 0.08)
    static let viaSurface = Color(red: 0.12, green: 0.12, blue: 0.16)
    static let viaText = Color.white
    static let viaTextSecondary = Color(white: 0.6)
}

struct ViaButtonStyle: ButtonStyle {
    var isDestructive = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(isDestructive ? Color.viaAccent : Color.viaPrimary)
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct ViaTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<_Label>) -> some View {
        configuration
            .font(.system(size: 16))
            .foregroundColor(.viaText)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.viaSurface)
            .cornerRadius(12)
    }
}
