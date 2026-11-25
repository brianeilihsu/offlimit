import SwiftUI

@main
struct OffLimitApp: App {
    @StateObject private var manager = BlockManager()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(manager)
        }
    }
}
