import SwiftUI

struct CustomersView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd    = false
    @State private var editCustomer: Customer? = nil
    @State private var searchText = ""

    var filtered: [Customer] {
        guard !searchText.isEmpty else { return store.customers }
        return store.customers.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.phone.contains(searchText) || $0.email.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundColor(Color.nfTextDim)
                TextField("Search customers…", text: $searchText)
                    .font(.nfBody()).foregroundColor(Color.nfText)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill").foregroundColor(Color.nfTextDim)
                    }
                }
            }
            .padding(11)
            .background(Color.nfBgSoft)
            .cornerRadius(12)
            .padding(.horizontal, 16).padding(.top, 10)

            if filtered.isEmpty {
                Spacer()
                NFEmptyState(icon: "person.2.fill", title: "No Customers", subtitle: "Add your first customer")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { customer in
                            CustomerCard(customer: customer,
                                         orderCount: store.orders.filter { $0.customerId == customer.id }.count,
                                         totalSpent: store.sales.filter { $0.customerId == customer.id }.reduce(0) { $0 + $1.total })
                                .contextMenu {
                                    Button(action: { editCustomer = customer }) { Label("Edit", systemImage: "pencil") }
                                    Button(role: .destructive, action: { store.deleteCustomer(customer) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .background(Color.nfBg.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAdd = true }) {
                    Image(systemName: "plus.circle.fill").foregroundColor(Color.nfBrown).font(.system(size: 22))
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddCustomerView() }
        .sheet(item: $editCustomer) { AddCustomerView(editing: $0) }
    }
}

struct CustomerCard: View {
    let customer: Customer
    let orderCount: Int
    let totalSpent: Double

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color.nfYellow.opacity(0.4), Color.nfYellow.opacity(0.2)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                Text(String(customer.name.prefix(1)))
                    .font(.nfTitle3())
                    .foregroundColor(Color.nfBrownDark)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(customer.name).font(.nfHeadline()).foregroundColor(Color.nfText)
                if !customer.phone.isEmpty {
                    Label(customer.phone, systemImage: "phone.fill")
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
                if !customer.email.isEmpty {
                    Label(customer.email, systemImage: "envelope.fill")
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(String(format: "%.0f", totalSpent))")
                    .font(.nfTitle3()).foregroundColor(Color.nfGreen)
                Text("\(orderCount) orders")
                    .font(.nfSmall()).foregroundColor(Color.nfTextDim)
            }
        }
        .padding(14)
        .nfCard()
    }
}

struct AddCustomerView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: Customer? = nil

    @State private var name    = ""
    @State private var phone   = ""
    @State private var email   = ""
    @State private var address = ""
    @State private var notes   = ""
    @State private var showError = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "person.fill").font(.system(size: 36)).foregroundColor(Color.nfYellow)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 12) {
                        NFTextField(placeholder: "Full Name *", text: $name, icon: "person")
                        NFTextField(placeholder: "Phone Number", text: $phone, icon: "phone", keyboardType: .phonePad)
                        NFTextField(placeholder: "Email", text: $email, icon: "envelope", keyboardType: .emailAddress)
                        NFTextField(placeholder: "Address", text: $address, icon: "location")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ZStack(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Any notes about this customer…")
                                        .font(.nfBody()).foregroundColor(Color.nfTextDim)
                                        .padding(.horizontal, 16).padding(.vertical, 14)
                                }
                                TextEditor(text: $notes)
                                    .font(.nfBody()).foregroundColor(Color.nfText)
                                    .frame(minHeight: 70)
                                    .padding(.horizontal, 10).padding(.vertical, 8)
                            }
                            .background(Color.nfBgLight).cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text("Please enter customer name").font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton(editing != nil ? "Update Customer" : "Save Customer", icon: "checkmark") {
                        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { showError = true; return }
                        if var c = editing {
                            c.name = name; c.phone = phone; c.email = email; c.address = address; c.notes = notes
                            store.updateCustomer(c)
                        } else {
                            store.addCustomer(Customer(name: name, phone: phone, email: email, address: address, notes: notes))
                        }
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(editing != nil ? "Edit Customer" : "Add Customer")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .onAppear {
            if let c = editing { name = c.name; phone = c.phone; email = c.email; address = c.address; notes = c.notes }
        }
    }
}
