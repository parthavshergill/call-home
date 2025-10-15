import Foundation

struct Contact: Identifiable, Codable {
    let id: UUID
    var name: String
    var phoneNumber: String
    var priority: Priority
    var lastCalled: Date?

    enum Priority: Int, Codable, CaseIterable {
        case high = 0
        case medium = 1
        case low = 2

        var label: String {
            switch self {
            case .high: return "High"
            case .medium: return "Medium"
            case .low: return "Low"
            }
        }
    }

    init(id: UUID = UUID(), name: String, phoneNumber: String, priority: Priority, lastCalled: Date? = nil) {
        self.id = id
        self.name = name
        self.phoneNumber = phoneNumber
        self.priority = priority
        self.lastCalled = lastCalled
    }
}

class ContactStore: ObservableObject {
    @Published var contacts: [Contact] = []

    private let saveKey = "SavedContacts"

    init() {
        load()
    }

    func add(_ contact: Contact) {
        contacts.append(contact)
        contacts.sort { $0.priority.rawValue < $1.priority.rawValue }
        save()
    }

    func update(_ contact: Contact) {
        if let index = contacts.firstIndex(where: { $0.id == contact.id }) {
            contacts[index] = contact
            save()
        }
    }

    func delete(at offsets: IndexSet) {
        contacts.remove(atOffsets: offsets)
        save()
    }

    func markCalled(_ contact: Contact) {
        var updated = contact
        updated.lastCalled = Date()
        update(updated)
    }

    func topContacts(limit: Int = 3) -> [Contact] {
        return Array(contacts.prefix(limit))
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(contacts) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([Contact].self, from: data) {
            contacts = decoded
        }
    }
}
