import SwiftData
import SwiftUI

@main
struct SurplusApp: App {
    private let container: ModelContainer

    init() {
        do {
            container = try SurplusSchema.makeContainer()
        } catch {
            // Never silently wipe: a failed open means a migration problem the user must hear about.
            fatalError("Could not open the Surplus data store: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            PlaceholderView()
        }
        .modelContainer(container)
    }
}
