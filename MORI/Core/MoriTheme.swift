import SwiftUI
import UIKit

enum MoriTheme {
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let surfaceRaised = Color(uiColor: .tertiarySystemGroupedBackground)
    static let mint = adaptive(light: 0x287052, dark: 0x8CE3B5)
    static let mintStrong = adaptive(light: 0x1E6247, dark: 0x67C998)
    static let apricot = adaptive(light: 0xB55F2C, dark: 0xF1A16F)
    static let lavender = adaptive(light: 0x6552A6, dark: 0xB8A7EE)
    static let sky = adaptive(light: 0x26709A, dark: 0x7BC3EA)
    static let primaryText = Color(uiColor: .label)
    static let secondaryText = Color(uiColor: .secondaryLabel)
    static let hairline = Color(uiColor: .separator).opacity(0.45)
    static let onAccent = Color(uiColor: .systemBackground)

    private static func adaptive(light: UInt, dark: UInt) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    static func ritual(_ accent: RitualAccent) -> Color {
        switch accent {
        case .mint: MoriTheme.mint
        case .apricot: MoriTheme.apricot
        case .lavender: MoriTheme.lavender
        case .sky: MoriTheme.sky
        }
    }
}

private extension UIColor {
    convenience init(hex: UInt) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

struct GlassCard: ViewModifier {
    var padding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(MoriTheme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(MoriTheme.hairline, lineWidth: 1)
                    }
            }
    }
}

extension View {
    func glassCard(padding: CGFloat = 20) -> some View {
        modifier(GlassCard(padding: padding))
    }
}

enum MoriHaptics {
    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
