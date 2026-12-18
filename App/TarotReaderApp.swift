import CoreKit
import JournalFeature
import ParlourFeature
import PaywallFeature
import SwiftData
import SwiftUI

@main
struct TarotReaderApp: App {
    private let container: ModelContainer

    init() {
        #if DEBUG
            AppConfig.main.assertComplete()
        #endif
        do {
            // Feature modules add their @Model types here as they land.
            container = try PersistenceContainer.make(for: [])
        } catch {
            fatalError("Could not open the local store: \(error)")
        }
        Log.app.info("Launched")
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Parlour", systemImage: "sparkles") { ParlourView() }
                Tab("Journal", systemImage: "book") { JournalView() }
                Tab("Readings", systemImage: "seal") { PaywallView() }
            }
        }
        .modelContainer(container)
    }
}
