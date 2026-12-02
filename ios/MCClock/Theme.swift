import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255.0,
            green: Double((hex >> 8) & 0xff) / 255.0,
            blue: Double(hex & 0xff) / 255.0
        )
    }

    static let mcGreen = Color(hex: 0x7FB238)
    static let mcGreenDark = Color(hex: 0x5B8731)
    static let appBg = Color(hex: 0x141414)
    static let appBgElev = Color(hex: 0x1F1F1F)
    static let appSurface = Color(hex: 0x262626)
    static let appSurfaceLight = Color(hex: 0x333333)
    static let appBorder = Color(hex: 0x3A3A3A)
    static let appText = Color(hex: 0xF2F2F2)
    static let appTextSecondary = Color(hex: 0xB8B8B8)
    static let appTextDim = Color(hex: 0x7A7A7A)
}

enum McFont {
    static func bold(_ size: CGFloat) -> Font {
        .custom("Silkscreen-Bold", size: size)
    }

    static func body(_ size: CGFloat) -> Font {
        .custom("Silkscreen-Bold", size: size)
    }
}

struct McCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(Color.appSurface)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.appBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct McButtonStyle: ButtonStyle {
    var primary = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(McFont.bold(12))
            .foregroundStyle(primary ? Color.appText : Color.mcGreen)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(primary ? Color.mcGreenDark : Color.appSurface)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(primary ? Color.mcGreen : Color.appBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
