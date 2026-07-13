import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd   = false
    @State private var filterStatus: OrderStatus? = nil
    @State private var selectedOrder: Order? = nil

    var filtered: [Order] {
        store.orders.filter { filterStatus == nil || $0.status == filterStatus }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Status filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isActive: filterStatus == nil) { filterStatus = nil }
                    ForEach(OrderStatus.allCases) { s in
                        FilterChip(title: s.rawValue, isActive: filterStatus == s,
                                   color: Color(hex: s.colorHex)) { filterStatus = filterStatus == s ? nil : s }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 8)
            }
            .background(Color.nfBg)

            if filtered.isEmpty {
                Spacer()
                NFEmptyState(icon: "cart.fill", title: "No Orders", subtitle: "Create your first order")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { order in
                            OrderCard(order: order,
                                      customer: store.customer(id: order.customerId))
                                .onTapGesture { selectedOrder = order }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { store.deleteOrder(order) } label: {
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
        .sheet(isPresented: $showAdd) { AddOrderView() }
        .sheet(item: $selectedOrder) { OrderDetailView(order: $0) }
    }
}

struct OrderCard: View {
    let order: Order
    let customer: Customer?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(customer?.name ?? "Unknown Customer")
                        .font(.nfHeadline()).foregroundColor(Color.nfText)
                    Text("Order #" + String(order.id.uuidString.prefix(8)))
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
                Spacer()
                NFStatusBadge(text: order.status.rawValue, color: Color(hex: order.status.colorHex))
            }

            Divider().background(Color.nfDivider)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(order.items) { item in
                        Text("\(item.category.emoji) \(String(format: "%.0f", item.quantity)) \(item.category.unit) × $\(String(format: "%.2f", item.pricePerUnit))")
                            .font(.nfCaption()).foregroundColor(Color.nfTextSec)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("$\(String(format: "%.2f", order.total))")
                        .font(.nfTitle3()).foregroundColor(Color.nfGreen)
                    Text(order.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
            }

            if let dd = order.deliveryDate {
                Label("Delivery: " + dd.formatted(date: .abbreviated, time: .omitted), systemImage: "truck.box.fill")
                    .font(.nfSmall()).foregroundColor(Color.nfBrownLight)
            }
        }
        .padding(14)
        .nfCard()
    }
}

struct OrderDetailView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var order: Order

    @State private var status: OrderStatus
    @State private var showConfirm = false

    init(order: Order) {
        self.order = order
        _status = State(initialValue: order.status)
    }

    var customer: Customer? { store.customer(id: order.customerId) }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Order #" + String(order.id.uuidString.prefix(8).uppercased()))
                            .font(.nfTitle3()).foregroundColor(Color.nfText)
                        NFStatusBadge(text: status.rawValue, color: Color(hex: status.colorHex))
                    }
                    .padding(.top, 8)

                    // Customer info
                    if let c = customer {
                        VStack(alignment: .leading, spacing: 8) {
                            NFSectionHeader(title: "Customer")
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle().fill(Color.nfYellow.opacity(0.3)).frame(width: 40, height: 40)
                                    Text(String(c.name.prefix(1))).font(.nfHeadline()).foregroundColor(Color.nfBrownDark)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(c.name).font(.nfBody()).foregroundColor(Color.nfText)
                                    if !c.phone.isEmpty { Text(c.phone).font(.nfSmall()).foregroundColor(Color.nfTextDim) }
                                }
                            }
                            .padding(12).nfCard()
                        }
                        .padding(.horizontal, 20)
                    }

                    // Items
                    VStack(alignment: .leading, spacing: 8) {
                        NFSectionHeader(title: "Order Items")
                        ForEach(order.items) { item in
                            HStack {
                                Text(item.category.emoji + " " + item.category.rawValue)
                                    .font(.nfBody()).foregroundColor(Color.nfText)
                                Spacer()
                                Text(String(format: "%.0f", item.quantity) + " " + item.category.unit)
                                    .font(.nfCaption()).foregroundColor(Color.nfTextSec)
                                Text("× $" + String(format: "%.2f", item.pricePerUnit))
                                    .font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                Text("= $" + String(format: "%.2f", item.total))
                                    .font(.nfCaption()).foregroundColor(Color.nfGreen)
                            }
                            .padding(10)
                            .background(Color.nfBgLight).cornerRadius(10)
                        }
                        HStack {
                            Text("Total").font(.nfHeadline()).foregroundColor(Color.nfText)
                            Spacer()
                            Text("$" + String(format: "%.2f", order.total))
                                .font(.nfTitle2()).foregroundColor(Color.nfGreenAct)
                        }
                        .padding(.horizontal, 4)
                    }
                    .padding(.horizontal, 20)

                    // Status picker
                    VStack(alignment: .leading, spacing: 8) {
                        NFSectionHeader(title: "Update Status")
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(OrderStatus.allCases) { s in
                                Button(action: {
                                    withAnimation(.spring()) { status = s }
                                    var updated = order; updated.status = s
                                    store.updateOrder(updated)
                                    showConfirm = true
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { showConfirm = false }
                                }) {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(Color(hex: s.colorHex))
                                            .frame(width: 8, height: 8)
                                        Text(s.rawValue).font(.nfCaption())
                                            .foregroundColor(status == s ? Color.nfBrownDark : Color.nfTextDim)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(status == s ? Color(hex: s.colorHex).opacity(0.25) : Color.nfBgSoft)
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    if !order.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            NFSectionHeader(title: "Notes")
                            Text(order.notes).font(.nfBody()).foregroundColor(Color.nfTextSec)
                                .padding(12).nfCard()
                        }
                        .padding(.horizontal, 20)
                    }

                    if showConfirm {
                        Text("Status updated!").font(.nfCaption()).foregroundColor(Color.nfGreenAct)
                            .transition(.opacity)
                    }

                    Spacer(minLength: 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Order Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Close") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
    }
}

struct AddOrderView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    @State private var customerId: UUID? = nil
    @State private var date          = Date()
    @State private var deliveryDate: Date? = nil
    @State private var hasDelivery   = false
    @State private var items: [OrderItem] = []
    @State private var notes         = ""
    @State private var showError     = false
    @State private var errorMsg      = ""

    // Item builder
    @State private var itemCat       = ProductionCategory.eggs
    @State private var itemQty       = ""
    @State private var itemPrice     = ""

    var total: Double { items.reduce(0) { $0 + $1.total } }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "cart.fill").font(.system(size: 34)).foregroundColor(Color.nfYellow)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        // Customer
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Customer *").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            if store.customers.isEmpty {
                                Text("Add a customer first").font(.nfSmall()).foregroundColor(Color.nfDanger)
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(store.customers) { c in
                                            Button(action: { customerId = c.id }) {
                                                Text(c.name)
                                                    .font(.nfCaption())
                                                    .foregroundColor(customerId == c.id ? Color.nfBrownDark : Color.nfTextDim)
                                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                                    .background(customerId == c.id ? Color.nfYellow : Color.nfBgSoft)
                                                    .cornerRadius(20)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Order Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        Toggle(isOn: $hasDelivery) {
                            Text("Set Delivery Date").font(.nfBody()).foregroundColor(Color.nfText)
                        }
                        .tint(Color.nfYellow)
                        .padding(.horizontal, 4)

                        if hasDelivery {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Delivery Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                DatePicker("", selection: Binding(
                                    get: { deliveryDate ?? Date() },
                                    set: { deliveryDate = $0 }
                                ), in: date..., displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                            }
                        }

                        Divider().background(Color.nfDivider)

                        // Item builder
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Add Items").font(.nfTitle3()).foregroundColor(Color.nfText)

                            HStack(spacing: 8) {
                                ForEach(ProductionCategory.allCases) { cat in
                                    Button(action: { itemCat = cat }) {
                                        Text(cat.emoji + " " + cat.rawValue)
                                            .font(.nfSmall())
                                            .foregroundColor(itemCat == cat ? Color.nfBrownDark : Color.nfTextDim)
                                            .padding(.horizontal, 10).padding(.vertical, 7)
                                            .background(itemCat == cat ? Color.nfYellow : Color.nfBgSoft)
                                            .cornerRadius(16)
                                    }
                                }
                            }

                            HStack(spacing: 10) {
                                NFTextField(placeholder: "Qty", text: $itemQty, keyboardType: .decimalPad)
                                NFTextField(placeholder: "$/unit", text: $itemPrice, keyboardType: .decimalPad)
                                Button(action: addItem) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(Color.nfYellow)
                                }
                            }

                            if !items.isEmpty {
                                VStack(spacing: 6) {
                                    ForEach(items) { item in
                                        HStack {
                                            Text(item.category.emoji + " \(String(format: "%.0f", item.quantity)) \(item.category.unit)")
                                                .font(.nfCaption()).foregroundColor(Color.nfText)
                                            Spacer()
                                            Text("$\(String(format: "%.2f", item.total))")
                                                .font(.nfCaption()).foregroundColor(Color.nfGreen)
                                            Button(action: { items.removeAll { $0.id == item.id } }) {
                                                Image(systemName: "xmark.circle.fill").foregroundColor(Color.nfTextDim).font(.system(size: 16))
                                            }
                                        }
                                        .padding(8).background(Color.nfBgSoft).cornerRadius(8)
                                    }
                                    HStack {
                                        Text("Total").font(.nfHeadline()).foregroundColor(Color.nfText)
                                        Spacer()
                                        Text("$\(String(format: "%.2f", total))").font(.nfTitle3()).foregroundColor(Color.nfGreenAct)
                                    }
                                    .padding(.horizontal, 4)
                                }
                            }
                        }

                        NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text(errorMsg).font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton("Create Order", icon: "checkmark") { saveOrder() }
                        .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("New Order")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
    }

    private func addItem() {
        guard let qty = Double(itemQty.replacingOccurrences(of: ",", with: ".")), qty > 0,
              let price = Double(itemPrice.replacingOccurrences(of: ",", with: ".")), price >= 0 else { return }
        items.append(OrderItem(category: itemCat, quantity: qty, pricePerUnit: price))
        itemQty = ""; itemPrice = ""
    }

    private func saveOrder() {
        showError = false
        guard let cid = customerId else { errorMsg = "Select a customer."; showError = true; return }
        guard !items.isEmpty else { errorMsg = "Add at least one item."; showError = true; return }
        let order = Order(customerId: cid, date: date, deliveryDate: hasDelivery ? deliveryDate : nil,
                          status: .pending, items: items, notes: notes)
        store.addOrder(order)
        dismiss.wrappedValue.dismiss()
    }
}
