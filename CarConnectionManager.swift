import Foundation
import ExternalAccessory
import Combine

class CarConnectionManager: NSObject, ObservableObject {
    @Published var isConnectedToCar = false
    private var sessionCheckTimer: Timer?
    private var lastNotificationTime: Date?
    private let notificationCooldown: TimeInterval = 3600 // 1 hour between notifications

    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accessoryConnected),
            name: .EAAccessoryDidConnect,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accessoryDisconnected),
            name: .EAAccessoryDidDisconnect,
            object: nil
        )
    }

    func startMonitoring() {
        EAAccessoryManager.shared().registerForLocalNotifications()
        checkCurrentConnection()

        // Poll every 30 seconds as backup
        sessionCheckTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            self?.checkCurrentConnection()
        }
    }

    private func checkCurrentConnection() {
        let accessories = EAAccessoryManager.shared().connectedAccessories
        let wasConnected = isConnectedToCar

        // Check for CarPlay or car audio accessories
        isConnectedToCar = accessories.contains { accessory in
            accessory.name.lowercased().contains("carplay") ||
            accessory.name.lowercased().contains("car") ||
            accessory.protocolStrings.contains("com.apple.carplay")
        }

        // Trigger notification on new connection
        if isConnectedToCar && !wasConnected {
            handleCarConnection()
        }
    }

    @objc private func accessoryConnected(notification: Notification) {
        checkCurrentConnection()
    }

    @objc private func accessoryDisconnected(notification: Notification) {
        checkCurrentConnection()
    }

    private func handleCarConnection() {
        // Check cooldown
        if let lastTime = lastNotificationTime,
           Date().timeIntervalSince(lastTime) < notificationCooldown {
            return
        }

        lastNotificationTime = Date()
        NotificationManager.shared.sendCallReminder()
    }

    deinit {
        sessionCheckTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
}
