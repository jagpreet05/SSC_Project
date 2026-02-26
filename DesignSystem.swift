import SwiftUI

// MARK: - Theme Tokens
/// Centralized design system for LocalLens.
/// Rationale: a single source of truth means every visual change propagates everywhere.
struct Theme {
    // MARK: Core Colors
    /// Deep indigo — anchors the brand. Calm, trustworthy, not corporate.
    static let primary = Color(red: 0.25, green: 0.20, blue: 0.65)
    /// Saffron amber — warmth, India's cultural identity, human connection.
    static let accent  = Color(red: 0.96, green: 0.62, blue: 0.18)
    /// Muted teal — used for nature/spiritual categories. Cooler sibling of accent.
    static let teal    = Color(red: 0.18, green: 0.62, blue: 0.62)
    /// Safe green — confined to verified badges and safety status only.
    static let success = Color(red: 0.17, green: 0.73, blue: 0.47)
    /// Alert red — used only for SOS and destructive actions.
    static let danger  = Color(red: 0.92, green: 0.26, blue: 0.26)

    // MARK: Surface Colors
    static let background    = Color(uiColor: .systemGroupedBackground)
    static let surface       = Color(uiColor: .secondarySystemGroupedBackground)
    static let surfaceElevated = Color(uiColor: .tertiarySystemGroupedBackground)

    // MARK: Gradients
    /// Hero gradient: deep indigo → rich purple. Used in headers and detail view banners.
    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.22, green: 0.17, blue: 0.60),
            Color(red: 0.45, green: 0.20, blue: 0.65)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// Warm accent gradient: saffron → deep amber. Used on booking CTAs.
    static let accentGradient = LinearGradient(
        colors: [
            Color(red: 0.96, green: 0.62, blue: 0.18),
            Color(red: 0.90, green: 0.44, blue: 0.10)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    /// Subtle card shimmer for experience category cards.
    static func categoryGradient(_ color: Color) -> LinearGradient {
        LinearGradient(colors: [color.opacity(0.85), color], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    // MARK: Spacing & Shape
    static let padding: CGFloat        = 20
    static let paddingSmall: CGFloat   = 12
    static let spacing: CGFloat        = 16
    static let cornerRadius: CGFloat   = 18
    static let cornerRadiusSmall: CGFloat = 12
    static let shadowRadius: CGFloat   = 14
}

// MARK: - Category Colors
extension Color {
    static func categoryColor(for category: String) -> Color {
        switch category {
        case "Food":        return Color(red: 0.96, green: 0.62, blue: 0.18)  // amber
        case "History":     return Color(red: 0.25, green: 0.20, blue: 0.65)  // indigo
        case "Art":         return Color(red: 0.75, green: 0.25, blue: 0.75)  // purple
        case "Architecture":return Color(red: 0.18, green: 0.50, blue: 0.80)  // blue
        case "Spiritual":   return Color(red: 0.18, green: 0.62, blue: 0.62)  // teal
        case "Nature":      return Color(red: 0.22, green: 0.63, blue: 0.36)  // green
        default:            return Color(red: 0.50, green: 0.50, blue: 0.55)  // grey
        }
    }
}

// MARK: - Reusable View Modifiers

/// Glass card: frosted material with subtle shadow. Used for overlay cards on the map.
struct GlassBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .cornerRadius(Theme.cornerRadius)
            .shadow(color: .black.opacity(0.12), radius: Theme.shadowRadius, x: 0, y: 4)
    }
}

/// Elevated card: clean white with soft shadow. Used for guide cards and list rows.
struct CardBackground: ViewModifier {
    var radius: CGFloat = Theme.cornerRadius
    func body(content: Content) -> some View {
        content
            .background(Theme.surface)
            .cornerRadius(radius)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 3)
    }
}

extension View {
    func glassStyle() -> some View { self.modifier(GlassBackground()) }
    func cardStyle(radius: CGFloat = Theme.cornerRadius) -> some View { self.modifier(CardBackground(radius: radius)) }
}

// MARK: - Reusable Components

/// Pill-shaped tag. Pass any background color.
struct TagView: View {
    let label: String
    var color: Color = Theme.primary
    var textColor: Color = .white
    var filled: Bool = false

    var body: some View {
        Text(label)
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(filled ? color : color.opacity(0.12))
            .foregroundColor(filled ? textColor : color)
            .clipShape(Capsule())
    }
}

/// Verified badge.
struct VerifiedBadge: View {
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 12))
            Text("Verified")
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundColor(Theme.success)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.success.opacity(0.12))
        .clipShape(Capsule())
    }
}

/// Star rating row.
struct StarRatingView: View {
    let rating: Double
    let reviewCount: Int
    var fontSize: CGFloat = 13
    var color: Color = Theme.accent

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.system(size: fontSize - 1))
                .foregroundColor(color)
            Text(String(format: "%.1f", rating))
                .font(.system(size: fontSize, weight: .semibold))
                .foregroundColor(.primary)
            if reviewCount > 0 {
                Text("(\(reviewCount))")
                    .font(.system(size: fontSize - 1))
                    .foregroundColor(.secondary)
            }
        }
    }
}

/// Section header — uppercase caption.
struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title.uppercased())
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(.secondary)
            .tracking(1.2)
            .padding(.horizontal, Theme.padding)
            .padding(.top, 8)
    }
}

/// Primary CTA button (gradient fill).
struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.heroGradient)
            .foregroundColor(.white)
            .cornerRadius(Theme.cornerRadiusSmall)
        }
    }
}

/// Secondary (outlined) button.
struct SecondaryButton: View {
    let title: String
    let icon: String?
    var color: Color = Theme.primary
    let action: () -> Void

    init(_ title: String, icon: String? = nil, color: Color = Theme.primary, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.color = color
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color.opacity(0.10))
            .foregroundColor(color)
            .cornerRadius(Theme.cornerRadiusSmall)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cornerRadiusSmall)
                    .stroke(color.opacity(0.25), lineWidth: 1)
            )
        }
    }
}
