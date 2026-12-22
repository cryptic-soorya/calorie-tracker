import SwiftUI

/// Floating Liquid Glass bar: Today · Coach · [Camera] · Progress · Stack (PRD §6.3).
struct FloatingTabBar: View {
    @Binding var selection: AppTab
    let onCamera: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            tab(.today)
            tab(.coach)
            CameraButton(action: onCamera)
                .offset(y: -12) // raised above the bar
                .frame(maxWidth: .infinity)
            tab(.progress)
            tab(.stack)
        }
        .padding(.horizontal, 8)
        .frame(height: 72)
        .glassEffect(.regular, in: Capsule())
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func tab(_ tab: AppTab) -> some View {
        let isSelected = selection == tab
        return Button {
            selection = tab
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 20, weight: .medium))
                    .symbolVariant(isSelected ? .fill : .none)
                    .symbolEffect(.bounce, value: isSelected)
                Text(tab.title)
                    .font(Typography.caption)
            }
            .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textSecondary.opacity(0.7))
            .frame(maxWidth: .infinity, minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
