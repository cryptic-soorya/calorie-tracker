import SwiftUI

/// The one solid-white action in the tab bar, with a soft halo pulse every ~2.4 s (PRD §6.4).
struct CameraButton: View {
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        Button {
            Haptics.light()
            action()
        } label: {
            Image(systemName: "camera.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.bg)
                .frame(width: 60, height: 60)
                .background(Theme.textPrimary, in: Circle())
                .background {
                    Circle()
                        .stroke(Theme.textPrimary.opacity(0.5), lineWidth: 2)
                        .scaleEffect(pulse ? 1.6 : 1)
                        .opacity(pulse ? 0 : 0.8)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Log a meal")
        .onAppear {
            guard !reduceMotion else { return }
            // 1.0 s expanding ring + 1.4 s rest = 2.4 s cycle.
            withAnimation(.easeOut(duration: 1.0).delay(1.4).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
    }
}
