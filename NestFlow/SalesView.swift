import SwiftUI

struct SalesView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd = false

    var todaySales: [Sale] {
        let cal = Calendar.current
        return store.sales.filter { cal.isDateInToday($0.date) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Revenue banner
            HStack(spacing: 0) {
                RevenuePill(label: "Today",  value: store.todayRevenue(), color: Color.nfYellow)
                Divider().frame(height: 36).background(Color.nfDivider)
                RevenuePill(label: "Month",  value: store.monthRevenue(), color: Color.nfGreen)
                Divider().frame(height: 36).background(Color.nfDivider)
                RevenuePill(label: "Total",  value: store.totalRevenue(), color: Color.nfBrown)
            }
            .padding(.vertical, 10)
            .background(Color.nfBgSoft)

            if store.sales.isEmpty {
                Spacer()
                NFEmptyState(icon: "dollarsign.circle.fill", title: "No Sales", subtitle: "Record your first sale")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(store.sales.sorted { $0.date > $1.date }) { sale in
                            SaleRow(sale: sale,
                                    customerName: sale.customerId.flatMap { id in store.customers.first { $0.id == id }?.name })
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { store.deleteSale(sale) } label: {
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
        .sheet(isPresented: $showAdd) { AddSaleView() }
    }
}

struct RevenuePill: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text("$\(String(format: "%.0f", value))").font(.nfTitle3()).foregroundColor(color)
            Text(label).font(.nfSmall()).foregroundColor(Color.nfTextDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }
}

struct SaleRow: View {
    let sale: Sale
    let customerName: String?

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.nfGreen.opacity(0.2)).frame(width: 44, height: 44)
                Image(systemName: "checkmark.circle.fill").font(.system(size: 22)).foregroundColor(Color.nfGreen)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(customerName ?? "Direct Sale")
                    .font(.nfHeadline()).foregroundColor(Color.nfText)
                HStack(spacing: 4) {
                    ForEach(sale.items) { item in
                        Text(item.category.emoji + " \(String(format: "%.0f", item.quantity))")
                            .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("$\(String(format: "%.2f", sale.total))")
                    .font(.nfTitle3()).foregroundColor(Color.nfGreenAct)
                Text(sale.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.nfSmall()).foregroundColor(Color.nfTextDim)
            }
        }
        .padding(12)
        .nfCard()
    }
}

struct AddSaleView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    @State private var customerId: UUID? = nil
    @State private var date       = Date()
    @State private var items: [OrderItem] = []
    @State private var notes      = ""
    @State private var itemCat    = ProductionCategory.eggs
    @State private var itemQty    = ""
    @State private var itemPrice  = ""
    @State private var showError  = false
    @State private var errorMsg   = ""

    var total: Double { items.reduce(0) { $0 + $1.total } }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfGreen.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "dollarsign.circle.fill").font(.system(size: 36)).foregroundColor(Color.nfGreen)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Customer (optional)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    Button(action: { customerId = nil }) {
                                        Text("Walk-in")
                                            .font(.nfCaption())
                                            .foregroundColor(customerId == nil ? Color.nfBrownDark : Color.nfTextDim)
                                            .padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(customerId == nil ? Color.nfYellow : Color.nfBgSoft)
                                            .cornerRadius(20)
                                    }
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

                        Divider().background(Color.nfDivider)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Items Sold").font(.nfTitle3()).foregroundColor(Color.nfText)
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
                                    Image(systemName: "plus.circle.fill").font(.system(size: 32)).foregroundColor(Color.nfYellow)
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
                                        Text("$\(String(format: "%.2f", total))").font(.nfTitle2()).foregroundColor(Color.nfGreenAct)
                                    }.padding(.horizontal, 4)
                                }
                            }
                        }

                        NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text(errorMsg).font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton("Record Sale", icon: "checkmark", color: Color.nfGreen) {
                        guard !items.isEmpty else { errorMsg = "Add at least one item."; showError = true; return }
                        let sale = Sale(customerId: customerId, date: date, items: items, notes: notes)
                        store.addSale(sale)
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Record Sale")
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
}
