import SwiftUI

@main
struct CallHomeApp: App {
    @StateObject private var carConnectionManager = CarConnectionManager()
    @StateObject private var contactStore = ContactStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(carConnectionManager)
                .environmentObject(contactStore)
                .onAppear {
                    NotificationManager.shared.requestAuthorization()
                    carConnectionManager.startMonitoring()
                }
        }
    }
}
