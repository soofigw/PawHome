import SwiftUI
import SwiftData

@main
struct PawHomeApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(
            for: [
                PetReport.self,
                Sighting.self,
                FrequentPlace.self,
                Contact.self,
                WelfareReport.self
            ]
        )
    }
}
