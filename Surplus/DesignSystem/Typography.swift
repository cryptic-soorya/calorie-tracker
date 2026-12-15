import SwiftUI

/// Font helpers (PRD §6.2). Space Grotesk for numbers/headings, Inter for body.
/// `Font.custom(_:size:relativeTo:)` scales with Dynamic Type and silently falls back
/// to the system font if the .ttf isn't bundled yet (task 0.9).
enum Typography {
    // PostScript names: verify in Font Book once the .ttf files are added.
    private static let headingFace = "SpaceGrotesk-SemiBold"
    private static let bodyFace = "Inter-Regular"

    static let screenTitle = Font.custom(headingFace, size: 34, relativeTo: .largeTitle)
    static let cardTitle = Font.custom(headingFace, size: 18, relativeTo: .headline)
    static let ringNumber = Font.custom(headingFace, size: 36, relativeTo: .largeTitle)
    static let body = Font.custom(bodyFace, size: 15, relativeTo: .body)
    static let caption = Font.custom(bodyFace, size: 12, relativeTo: .caption)
}

extension View {
    /// Big numbers and headings: tight tracking (-2 %).
    func headingTracking(size: CGFloat) -> some View {
        tracking(-0.02 * size)
    }

    /// Small uppercase section label (12 pt, +6 % tracking, secondary colour).
    func sectionLabel() -> some View {
        font(Typography.caption)
            .textCase(.uppercase)
            .tracking(0.06 * 12)
            .foregroundStyle(Theme.textSecondary)
    }
}
