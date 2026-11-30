import SwiftUI

@main
struct ElectribeStudioApp: App {
    @StateObject private var studio = StudioModel()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(studio)
                .preferredColorScheme(.dark)
        }
    }
}
