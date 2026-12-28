import SwiftUI

@main
struct BaoThucApp: App {
    @StateObject private var store = AlarmStore()

    init() {
        NotificationManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup { ContentView().environmentObject(store) }
    }
}
