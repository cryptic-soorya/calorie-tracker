import Foundation

/// The four real tabs. The camera button in the middle of the bar is an action, not a tab.
enum AppTab: CaseIterable, Hashable {
    case today, coach, progress, stack

    var title: String {
        switch self {
        case .today: "Today"
        case .coach: "Coach"
        case .progress: "Progress"
        case .stack: "Stack"
        }
    }

    var symbol: String {
        switch self {
        case .today: "sun.max"
        case .coach: "bubble.left"
        case .progress: "chart.xyaxis.line"
        case .stack: "pills"
        }
    }
}
