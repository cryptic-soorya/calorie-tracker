import SwiftData
import SwiftUI

/// Decides what to show at launch: onboarding until a `UserProfile` exists, then the app.
struct AppRootView: View {
    @Query private var profiles: [UserProfile]

    var body: some View {
        if profiles.isEmpty {
            OnboardingView()
        } else {
            RootTabView()
        }
    }
}
