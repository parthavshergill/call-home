import SwiftUI

struct ContentView: View {
    @EnvironmentObject var contactStore: ContactStore
    @EnvironmentObject var carConnectionManager: CarConnectionManager
    @State private var showingAddContact = false

    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        Text("Car Status:")
                        Spacer()
                        Text(carConnectionManager.isConnectedToCar ? "Connected" : "Disconnected")
                            .foregroundColor(carConnectionManager.isConnectedToCar ? .green : .secondary)
                    }
                }

                Section("Contacts") {
                    if contactStore.contacts.isEmpty {
                        Text("No contacts yet. Add someone to call!")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(contactStore.contacts) { contact in
                            NavigationLink(destination: EditContactView(contact: contact)) {
                                ContactRow(contact: contact)
                            }
                        }
                        .onDelete(perform: contactStore.delete)
                    }
                }
            }
            .navigationTitle("Call Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddContact = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddContact) {
                AddContactView()
            }
        }
    }
}

struct ContactRow: View {
    let contact: Contact

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(contact.name)
                    .font(.headline)
                Spacer()
                Text(contact.priority.label)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(priorityColor.opacity(0.2))
                    .foregroundColor(priorityColor)
                    .cornerRadius(4)
            }

            Text(contact.phoneNumber)
                .font(.subheadline)
                .foregroundColor(.secondary)

            if let lastCalled = contact.lastCalled {
                Text("Last called: \(lastCalled, style: .relative) ago")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var priorityColor: Color {
        switch contact.priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .blue
        }
    }
}

struct AddContactView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var contactStore: ContactStore

    @State private var name = ""
    @State private var phoneNumber = ""
    @State private var priority = Contact.Priority.high

    var body: some View {
        NavigationView {
            Form {
                TextField("Name", text: $name)
                TextField("Phone Number", text: $phoneNumber)
                    .keyboardType(.phonePad)

                Picker("Priority", selection: $priority) {
                    ForEach(Contact.Priority.allCases, id: \.self) { priority in
                        Text(priority.label).tag(priority)
                    }
                }
            }
            .navigationTitle("Add Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        let contact = Contact(name: name, phoneNumber: phoneNumber, priority: priority)
                        contactStore.add(contact)
                        dismiss()
                    }
                    .disabled(name.isEmpty || phoneNumber.isEmpty)
                }
            }
        }
    }
}

struct EditContactView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var contactStore: ContactStore

    let contact: Contact

    @State private var name: String
    @State private var phoneNumber: String
    @State private var priority: Contact.Priority

    init(contact: Contact) {
        self.contact = contact
        _name = State(initialValue: contact.name)
        _phoneNumber = State(initialValue: contact.phoneNumber)
        _priority = State(initialValue: contact.priority)
    }

    var body: some View {
        Form {
            TextField("Name", text: $name)
            TextField("Phone Number", text: $phoneNumber)
                .keyboardType(.phonePad)

            Picker("Priority", selection: $priority) {
                ForEach(Contact.Priority.allCases, id: \.self) { priority in
                    Text(priority.label).tag(priority)
                }
            }

            if let lastCalled = contact.lastCalled {
                Section("History") {
                    HStack {
                        Text("Last Called")
                        Spacer()
                        Text(lastCalled, style: .date)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section {
                Button("Call Now") {
                    let phoneNumber = contact.phoneNumber.filter { $0.isNumber }
                    if let url = URL(string: "tel://\(phoneNumber)") {
                        UIApplication.shared.open(url)
                        contactStore.markCalled(contact)
                    }
                }
            }
        }
        .navigationTitle("Edit Contact")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    var updated = contact
                    updated.name = name
                    updated.phoneNumber = phoneNumber
                    updated.priority = priority
                    contactStore.update(updated)
                    dismiss()
                }
                .disabled(name.isEmpty || phoneNumber.isEmpty)
            }
        }
    }
}
