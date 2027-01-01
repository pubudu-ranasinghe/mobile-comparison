import SwiftUI
import UIKit

private func uiColor(_ rgb: UInt32) -> UIColor {
    UIColor(red: CGFloat(rgb >> 16 & 0xFF) / 255, green: CGFloat(rgb >> 8 & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
}

private func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
    Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? uiColor(dark) : uiColor(light) })
}

extension Color {
    init(rgb: UInt32) { self.init(uiColor: uiColor(rgb)) }

    static let pocketBackground = dynamic(0xF7F6F3, 0x101012)
    static let surface = dynamic(0xFFFFFF, 0x1C1C1F)
    static let ink = dynamic(0x161618, 0xF4F4F5)
    static let muted = dynamic(0x6E6E76, 0x9A9AA3)
    static let chip = dynamic(0xECEAE5, 0x2A2A2F)
    static let barIdle = dynamic(0xD9D6CF, 0x3A3A41)
    static let accent = dynamic(0x4F5DFF, 0x7C86FF)
    static let danger = dynamic(0xE5484D, 0xF2555A)
}

extension Animation {
    /// The one spring: mass 1, stiffness 300, damping ratio 0.8.
    static let pocket = Animation.interpolatingSpring(
        mass: 1, stiffness: 300, damping: 2 * 0.8 * 300.0.squareRoot())
}
