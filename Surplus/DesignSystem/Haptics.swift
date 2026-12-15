import SwiftUI
import UIKit

/// Haptics for code that isn't a view (services, notification handlers).
/// Inside views, prefer `.sensoryFeedback(.success, trigger:)`.
enum Haptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
