import SwiftUI

// MARK: - Color Palette
extension Color {
    // Backgrounds
    static let bgPrimary   = Color(hex: "#F8FAFC")
    static let bgSecondary = Color(hex: "#EEF2F7")
    static let bgDepth     = Color(hex: "#E5EAF2")
    // Cards
    static let cardWhite   = Color(hex: "#FFFFFF")
    static let cardLight   = Color(hex: "#F1F5F9")
    // Separators
    static let sep1        = Color(hex: "#E2E8F0")
    static let sep2        = Color(hex: "#CBD5E1")
    // Blue accent
    static let accentBlue  = Color(hex: "#3B82F6")
    static let accentBlueDark = Color(hex: "#2563EB")
    static let accentBlueSoft = Color(hex: "#60A5FA")
    // Orange accent
    static let accentOrange     = Color(hex: "#F97316")
    static let accentOrangeSoft = Color(hex: "#FB923C")
    static let accentOrangeLight = Color(hex: "#FDBA74")
    // Status
    static let statusDone    = Color(hex: "#22C55E")
    static let statusActive  = Color(hex: "#3B82F6")
    static let statusWarn    = Color(hex: "#FACC15")
    static let statusError   = Color(hex: "#EF4444")
    // Text
    static let textPrimary   = Color(hex: "#0F172A")
    static let textSecondary = Color(hex: "#475569")
    static let textInactive  = Color(hex: "#94A3B8")
    // Glows
    static let glowBlue   = Color(red: 59/255, green: 130/255, blue: 246/255).opacity(0.25)
    static let glowOrange = Color(red: 249/255, green: 115/255, blue: 22/255).opacity(0.25)
    static let shadow     = Color.black.opacity(0.08)

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}

// MARK: - Typography
extension Font {
    static let displayLarge  = Font.system(size: 32, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 24, weight: .bold, design: .rounded)
    static let displaySmall  = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let headlineMd    = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let headlineSm    = Font.system(size: 15, weight: .semibold, design: .rounded)
    static let bodyMd        = Font.system(size: 15, weight: .regular, design: .rounded)
    static let bodySm        = Font.system(size: 13, weight: .regular, design: .rounded)
    static let caption       = Font.system(size: 11, weight: .medium, design: .rounded)
    static let monoSm        = Font.system(size: 12, weight: .medium, design: .monospaced)
}

// MARK: - Animations
extension Animation {
    static let spring1 = Animation.spring(response: 0.4, dampingFraction: 0.7)
    static let spring2 = Animation.spring(response: 0.5, dampingFraction: 0.75)
}

// MARK: - Custom Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headlineMd)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.accentBlue)
                    .shadow(color: .glowBlue, radius: 8, x: 0, y: 4)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring1, value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headlineMd)
            .foregroundColor(.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.sep1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring1, value: configuration.isPressed)
    }
}

struct OrangeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headlineSm)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.accentOrange)
                    .shadow(color: .glowOrange, radius: 6, x: 0, y: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring1, value: configuration.isPressed)
    }
}

struct SuccessButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headlineSm)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.statusDone)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring1, value: configuration.isPressed)
    }
}

// MARK: - Card View
struct CardView<Content: View>: View {
    let content: Content
    var padding: CGFloat = 16

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.cardWhite)
                    .shadow(color: .shadow, radius: 6, x: 0, y: 2)
            )
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let status: DeliveryStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(status.color)
            )
    }
}

struct TaskStatusBadge: View {
    let status: TaskStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(status.color))
    }
}

// MARK: - Custom Text Field
struct DBTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.bodySm)
                .foregroundColor(.textSecondary)
            TextField(placeholder.isEmpty ? title : placeholder, text: $text)
                .font(.bodyMd)
                .foregroundColor(.textPrimary)
                .keyboardType(keyboardType)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.bgSecondary)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.sep1, lineWidth: 1)
                        )
                )
        }
    }
}

struct DBTextEditor: View {
    let title: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.bodySm)
                .foregroundColor(.textSecondary)
            TextEditor(text: $text)
                .font(.bodyMd)
                .foregroundColor(.textPrimary)
                .frame(height: 80)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.bgSecondary)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.sep1, lineWidth: 1)
                        )
                )
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    var action: (() -> Void)? = nil
    var actionTitle: String = "See all"

    var body: some View {
        HStack {
            Text(title)
                .font(.headlineMd)
                .foregroundColor(.textPrimary)
            Spacer()
            if let action = action {
                Button(actionTitle, action: action)
                    .font(.bodySm)
                    .foregroundColor(.accentBlue)
            }
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    var action: (() -> Void)? = nil
    var actionTitle: String = "Add"

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.textInactive)
            Text(title)
                .font(.headlineMd)
                .foregroundColor(.textPrimary)
            Text(subtitle)
                .font(.bodySm)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
            if let action = action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .frame(maxWidth: 200)
            }
        }
        .padding(32)
    }
}
