import SwiftUI

// MARK: - Colour palette
extension Color {
    static let neoBackground  = Color(red: 0.91, green: 0.91, blue: 0.93)
    static let neoSurface     = Color(red: 0.91, green: 0.91, blue: 0.93)
    static let neoLight       = Color(red: 1.00, green: 1.00, blue: 1.00).opacity(0.85)
    static let neoDark        = Color(red: 0.70, green: 0.70, blue: 0.75).opacity(0.75)
    static let neoText        = Color(red: 0.22, green: 0.22, blue: 0.30)
    static let neoSecondary   = Color(red: 0.55, green: 0.55, blue: 0.65)
    static let neoAccent      = Color(red: 0.40, green: 0.52, blue: 0.98)

    static let priorityHigh   = Color(red: 1.0, green: 0.45, blue: 0.45)
    static let priorityMedium = Color(red: 1.0, green: 0.75, blue: 0.30)
    static let priorityLow    = Color(red: 0.40, green: 0.80, blue: 0.60)
}

// MARK: - Neumorphic raised surface
struct NeoRaisedStyle: ViewModifier {
    var cornerRadius: CGFloat = 16
    var padding: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.neoSurface)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.neoLight, radius: 6, x: -4, y: -4)
            .shadow(color: Color.neoDark,  radius: 6, x:  4, y:  4)
    }
}

// MARK: - Neumorphic inset (pressed) surface
struct NeoInsetStyle: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.neoSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.neoLight, lineWidth: 1)
                            .blur(radius: 1)
                            .offset(x: -1, y: -1)
                            .mask(RoundedRectangle(cornerRadius: cornerRadius).fill(LinearGradient(
                                colors: [.black, .clear], startPoint: .topLeading, endPoint: .bottomTrailing)))
                    )
                    .shadow(color: Color.neoDark,  radius: 4, x:  3, y:  3)
                    .shadow(color: Color.neoLight, radius: 4, x: -3, y: -3)
            )
    }
}

extension View {
    func neoRaised(cornerRadius: CGFloat = 16) -> some View {
        modifier(NeoRaisedStyle(cornerRadius: cornerRadius))
    }
    func neoInset(cornerRadius: CGFloat = 16) -> some View {
        modifier(NeoInsetStyle(cornerRadius: cornerRadius))
    }
}

// MARK: - Priority colour helper
extension Priority {
    var swiftUIColor: Color {
        switch self {
        case .high:   return .priorityHigh
        case .medium: return .priorityMedium
        case .low:    return .priorityLow
        }
    }
}
