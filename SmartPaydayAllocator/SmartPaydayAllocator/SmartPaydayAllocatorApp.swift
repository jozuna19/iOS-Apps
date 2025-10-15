import SwiftUI
import SwiftData

@main
struct SmartPaydayAllocatorApp: App {
    /// Creating the container up front lets us handle errors early and share it throughout the app.
    private var sharedModelContainer: ModelContainer = {
        let schema = Schema([Bill.self, Paycheck.self])
        let configuration = ModelConfiguration()
        do {
            return try ModelContainer(for: schema, configurations: configuration)
        } catch {
            fatalError("Failed to create ModelContainer: \(error.localizedDescription)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(sharedModelContainer)
    }
}
