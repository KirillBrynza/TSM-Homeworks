import SwiftUI
import FirebaseCore

@main
struct AutoMarketApp1: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
