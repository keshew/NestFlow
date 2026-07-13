import SwiftUI

@main
struct NestFlowApp: App {
    @StateObject private var store  = DataStore.shared
    @StateObject private var appVM  = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(appVM)
                .preferredColorScheme(appVM.colorScheme)
                .onAppear {
                    appVM.requestNotificationPermission()
                    appVM.scheduleNotifications()
                }
        }
    }
}
