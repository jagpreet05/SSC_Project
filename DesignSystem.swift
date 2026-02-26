import SwiftUI

/// Centralized design tokens for LocalLens to ensure a "defined" and premium look.
struct Theme {
    // Colors
    static let primary = Color("PrimaryColor", bundle: nil) // Fallback to blue if not defined in Assets
    static let secondary = Color.indigo
    static let accent = Color.orange
    static let background = Color(uiColor: .systemGroupedBackground)
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    
    // Gradients
    static let mainGradient = LinearGradient(
        colors: [Color.blue, Color.indigo],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Spacing
    static let padding: CGFloat = 20
    static let spacing: CGFloat = 16
    static let cornerRadius: CGFloat = 16
    static let shadowRadius: CGFloat = 10
}

extension Color {
    static let lensPrimary = Color.blue
    static let lensIndigo = Color.indigo
}

/// Reusable Glassmorphic Background
struct GlassBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: .black.opacity(0.1), radius: Theme.shadowRadius, x: 0, y: 4)
    }
}

extension View {
    func glassStyle() -> some View {
        self.modifier(GlassBackground())
    }
}

/// Reusable Section Header Style
struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title.uppercased())
            .font(.caption)
            .fontWeight(.bold)
            .foregroundColor(.secondary)
            .padding(.horizontal, Theme.padding)
            .padding(.top, 8)
    }
}
