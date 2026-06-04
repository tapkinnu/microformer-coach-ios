import SwiftUI

@main
struct MicroformerCoachApp: App {
    @StateObject private var store = ProgramStore()

    var body: some Scene {
        WindowGroup {
            ProgramLibraryView()
                .environmentObject(store)
                .preferredColorScheme(.dark) // instructor-friendly, high-contrast default
        }
    }
}
