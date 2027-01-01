import SwiftUI

@main
struct PocketApp: App {
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
