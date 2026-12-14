import SwiftUI

/// Temporary screen so Phase 0 has something to run. Replaced by RootTabView in task 1.5.
struct PlaceholderView: View {
    var body: some View {
        Text("Surplus")
            .font(.largeTitle.bold())
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0x1F / 255, green: 0x1F / 255, blue: 0x1F / 255))
    }
}

#Preview { PlaceholderView() }
