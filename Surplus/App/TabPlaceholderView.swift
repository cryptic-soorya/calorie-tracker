import SwiftUI

/// Stand-in for tabs that don't exist yet. Each real screen replaces one of these.
struct TabPlaceholderView: View {
    let title: String
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Typography.screenTitle).headingTracking(size: 34)
                .foregroundStyle(Theme.textPrimary)
                .staggeredAppear(index: 0)
            Text(note)
                .font(Typography.body)
                .foregroundStyle(Theme.textSecondary)
                .staggeredAppear(index: 1)
            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.bg)
    }
}
