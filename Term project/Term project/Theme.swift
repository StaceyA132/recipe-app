import SwiftUI
import UIKit

// All the app's colors live here. Each one has a light mode and a dark mode version.
enum Theme {
    static let green = adaptive(light: 0x1F5C3F, dark: 0x8FD3A8)
    static let yellow = adaptive(light: 0xFFD85E, dark: 0x5A4A12)
    static let tomato = adaptive(light: 0xD63A2F, dark: 0xFF7A6B)
    static let background = adaptive(light: 0xF6FAF3, dark: 0x101612)
    static let card = adaptive(light: 0xFFFFFF, dark: 0x1C2520)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

extension Font {
    // Rounded headings. They grow with the text size the person picked in Settings.
    static func heading(_ style: Font.TextStyle) -> Font {
        .system(style, design: .rounded, weight: .bold)
    }
}
