import SwiftUI

/// Rounded container. `.solid` = flat `surface` card with a 1 px `line` border (default look);
/// `.glass` = Liquid Glass, for floating things like the tab bar.
struct GlassCard<Content: View>: View {
    enum Style { case solid, glass }

    var style: Style = .solid
    var radius: CGFloat = 24
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        switch style {
        case .solid:
            content
                .padding(16)
                .background(Theme.surface, in: shape)
                .overlay(shape.strokeBorder(Theme.line, lineWidth: 1))
        case .glass:
            content
                .padding(16)
                .glassEffect(.regular, in: shape)
        }
    }
}
