import UserNotifications
import UIKit

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .carPlay]) { granted, error in
            if granted {
                self.setupNotificationCategories()
            }
        }
    }

    private func setupNotificationCategories() {
        let contactStore = ContactStore()
        let topContacts = contactStore.topContacts(limit: 3)

        var actions: [UNNotificationAction] = topContacts.map { contact in
            UNNotificationAction(
                identifier: "call_\(contact.id.uuidString)",
                title: "Call \(contact.name)",
                options: .foreground
            )
        }

        actions.append(UNNotificationAction(
            identifier: "view_all",
            title: "View All",
            options: .foreground
        ))

        let category = UNNotificationCategory(
            identifier: "CALL_REMINDER",
            actions: actions,
            intentIdentifiers: [],
            options: [.customDismissAction]
        )

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    func sendCallReminder() {
        let contactStore = ContactStore()
        let topContacts = contactStore.topContacts(limit: 3)

        guard !topContacts.isEmpty else { return }

        setupNotificationCategories() // Refresh actions with latest contacts

        let content = UNMutableNotificationContent()
        content.title = "Time to call someone?"
        content.body = topContacts.map { $0.name }.joined(separator: ", ")
        content.sound = .default
        content.categoryIdentifier = "CALL_REMINDER"

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil // Immediate
        )

        UNUserNotificationCenter.current().add(request)
    }

    // Handle notification actions
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let actionId = response.actionIdentifier

        if actionId.starts(with: "call_") {
            let contactId = String(actionId.dropFirst(5))
            if let uuid = UUID(uuidString: contactId) {
                makeCall(contactId: uuid)
            }
        }

        completionHandler()
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    private func makeCall(contactId: UUID) {
        let contactStore = ContactStore()
        guard let contact = contactStore.contacts.first(where: { $0.id == contactId }) else { return }

        let phoneNumber = contact.phoneNumber.filter { $0.isNumber }
        if let url = URL(string: "tel://\(phoneNumber)") {
            UIApplication.shared.open(url)
            contactStore.markCalled(contact)
        }
    }
}
