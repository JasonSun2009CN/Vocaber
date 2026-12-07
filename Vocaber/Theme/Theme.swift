import SwiftUI
import UIKit

/// Central design tokens. Warm paper + ink for reading, indigo for action.
enum Theme {
    static let indigo = Color(hex: 0x4F46E5)
    static let indigoDeep = Color(hex: 0x312E81)
    static let green = Color(hex: 0x22C55E)
    static let gold = Color.adaptive(light: 0xB77900, dark: 0xF0C04A)

    static let paper = Color.adaptive(light: 0xF7F5F0, dark: 0x101012)
    static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x1B1B1F)
    static let surfaceMuted = Color.adaptive(light: 0xF0EDE6, dark: 0x242429)
    static let ink = Color.adaptive(light: 0x1C1917, dark: 0xF4F4F2)
    static let muted = Color.adaptive(light: 0x6B6560, dark: 0xA6A29C)
    static let line = Color.adaptive(light: 0xE6E1D8, dark: 0x2C2C31)
    static let accentSoft = Color.adaptive(light: 0xEEF0FF, dark: 0x24244A)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor.hex(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    static func hex(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

enum Typography {
    static let pageTitle = Font.system(.largeTitle, design: .serif, weight: .bold)
    static let sectionTitle = Font.system(.title3, design: .serif, weight: .semibold)
    static let listWord = Font.system(.title3, design: .serif, weight: .semibold)
    static let cardWord = Font.system(.body, design: .serif, weight: .semibold)
}

struct PressableCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
