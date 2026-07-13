import SwiftUI

// MARK: - Color
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }

    static let nfBg         = Color(hex: "FFFBEB")
    static let nfBgSoft     = Color(hex: "FEF3C7")
    static let nfBgLight    = Color(hex: "FFF7ED")
    static let nfDivider    = Color(hex: "FDE68A")
    static let nfDividerStr = Color(hex: "FCD34D")

    static let nfYellow     = Color(hex: "FACC15")
    static let nfYellowAct  = Color(hex: "EAB308")
    static let nfYellowHint = Color(hex: "FDE047")

    static let nfGreen      = Color(hex: "22C55E")
    static let nfGreenAct   = Color(hex: "16A34A")
    static let nfGreenSoft  = Color(hex: "4ADE80")

    static let nfBrownDark  = Color(hex: "92400E")
    static let nfBrown      = Color(hex: "B45309")
    static let nfBrownLight = Color(hex: "D97706")

    static let nfGood       = Color(hex: "22C55E")
    static let nfWarning    = Color(hex: "FACC15")
    static let nfDanger     = Color(hex: "EF4444")
    static let nfInfo       = Color(hex: "3B82F6")
    static let nfOrange     = Color(hex: "F97316")

    static let nfText       = Color(hex: "78350F")
    static let nfTextSec    = Color(hex: "92400E")
    static let nfTextDim    = Color(hex: "A16207")
}

// MARK: - Font
extension Font {
    static func nfLargeTitle() -> Font { .system(size: 32, weight: .bold,     design: .rounded) }
    static func nfTitle()      -> Font { .system(size: 26, weight: .bold,     design: .rounded) }
    static func nfTitle2()     -> Font { .system(size: 22, weight: .bold,     design: .rounded) }
    static func nfTitle3()     -> Font { .system(size: 18, weight: .semibold, design: .rounded) }
    static func nfHeadline()   -> Font { .system(size: 16, weight: .semibold, design: .rounded) }
    static func nfBody()       -> Font { .system(size: 15, weight: .regular,  design: .rounded) }
    static func nfCaption()    -> Font { .system(size: 13, weight: .medium,   design: .rounded) }
    static func nfSmall()      -> Font { .system(size: 11, weight: .medium,   design: .rounded) }
}

// MARK: - View Modifiers
extension View {
    func nfCard() -> some View {
        self
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 2)
    }
    func nfSection() -> some View {
        self
            .background(Color.nfBgLight)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 1)
    }
    func nfYellowGlow() -> some View {
        self.shadow(color: Color.nfYellow.opacity(0.35), radius: 14, x: 0, y: 4)
    }
    func nfGreenGlow() -> some View {
        self.shadow(color: Color.nfGreen.opacity(0.25), radius: 14, x: 0, y: 4)
    }
}

// MARK: - Primary Button
struct NFPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var color: Color = .nfYellow
    let action: () -> Void
    @State private var pressed = false

    init(_ title: String, icon: String? = nil, color: Color = .nfYellow, action: @escaping () -> Void) {
        self.title = title; self.icon = icon; self.color = color; self.action = action
    }

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { pressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { pressed = false }
            }
            action()
        }) {
            HStack(spacing: 8) {
                if let ic = icon { Image(systemName: ic).font(.system(size: 15, weight: .semibold)) }
                Text(title).font(.nfHeadline())
            }
            .foregroundColor(Color.nfBrownDark)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(LinearGradient(colors: [color, color.opacity(0.85)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(14)
            .nfYellowGlow()
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
    }
}

// MARK: - Secondary Button
struct NFSecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    @State private var pressed = false

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title; self.icon = icon; self.action = action
    }

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { pressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { pressed = false }
            }
            action()
        }) {
            HStack(spacing: 8) {
                if let ic = icon { Image(systemName: ic).font(.system(size: 15, weight: .semibold)) }
                Text(title).font(.nfHeadline())
            }
            .foregroundColor(Color.nfBrownDark)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.nfBgLight)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.nfDividerStr, lineWidth: 1.5))
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
    }
}

// MARK: - Text Field
struct NFTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 10) {
            if let ic = icon {
                Image(systemName: ic)
                    .foregroundColor(Color.nfBrownLight)
                    .font(.system(size: 16))
                    .frame(width: 20)
            }
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .font(.nfBody())
                .foregroundColor(Color.nfText)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.nfBgLight)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
    }
}

// MARK: - Status Badge
struct NFStatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.nfSmall())
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(8)
    }
}

// MARK: - Metric Card
struct NFMetricCard: View {
    let title: String
    let value: String
    let icon: String
    let accent: Color
    var subtitle: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                ZStack {
                    Circle().fill(accent.opacity(0.15)).frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(accent)
                }
                Spacer()
            }
            Text(value)
                .font(.nfTitle2())
                .foregroundColor(Color.nfText)
            Text(title)
                .font(.nfCaption())
                .foregroundColor(Color.nfTextDim)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.nfSmall())
                    .foregroundColor(Color.nfGreen)
            }
        }
        .padding(14)
        .nfCard()
    }
}

// MARK: - Section Header
struct NFSectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title).font(.nfTitle3()).foregroundColor(Color.nfText)
            Spacer()
            if let act = actionTitle, let fn = action {
                Button(action: fn) {
                    Text(act).font(.nfCaption()).foregroundColor(Color.nfBrown)
                }
            }
        }
    }
}

// MARK: - Empty State
struct NFEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                Image(systemName: icon)
                    .font(.system(size: 36))
                    .foregroundColor(Color.nfYellow)
            }
            Text(title).font(.nfTitle3()).foregroundColor(Color.nfText)
            Text(subtitle).font(.nfBody()).foregroundColor(Color.nfTextDim)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Bar Chart
struct NFBarChart: View {
    let bars: [(label: String, value: Double, color: Color)]
    var showValues: Bool = true

    var maxValue: Double { bars.map(\.value).max() ?? 1 }

    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(bars.indices, id: \.self) { i in
                    VStack(spacing: 4) {
                        if showValues && bars[i].value > 0 {
                            Text(String(format: "%.0f", bars[i].value))
                                .font(.nfSmall())
                                .foregroundColor(Color.nfTextDim)
                        }
                        RoundedRectangle(cornerRadius: 6)
                            .fill(bars[i].color)
                            .frame(height: maxValue > 0
                                   ? max(4, CGFloat(bars[i].value / maxValue) * (geo.size.height - 30))
                                   : 4)
                        Text(bars[i].label)
                            .font(.nfSmall())
                            .foregroundColor(Color.nfTextDim)
                            .lineLimit(1)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Segmented Picker Style
struct NFSegmentedStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(Color.nfBgSoft)
            .cornerRadius(12)
    }
}
