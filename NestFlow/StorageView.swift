import SwiftUI

struct StorageView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd    = false
    @State private var editItem: StorageItem? = nil
    @State private var filterCat: ProductionCategory? = nil

    var filtered: [StorageItem] {
        store.storageItems.filter { filterCat == nil || $0.category == filterCat }
            .sorted { $0.dateAdded > $1.dateAdded }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Totals bar
            HStack(spacing: 0) {
                ForEach(ProductionCategory.allCases) { cat in
                    VStack(spacing: 2) {
                        Text(cat.emoji).font(.system(size: 18))
                        Text(String(format: "%.0f", store.totalStorage(for: cat)))
                            .font(.nfTitle3()).foregroundColor(Color.nfText)
                        Text(cat.unit).font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    }
                    .frame(maxWidth: .infinity)
                    if cat != .other { Divider().frame(height: 36).background(Color.nfDivider) }
                }
            }
            .padding(.vertical, 10)
            .background(Color.nfBgSoft)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isActive: filterCat == nil) { filterCat = nil }
                    ForEach(ProductionCategory.allCases) { cat in
                        FilterChip(title: cat.emoji + " " + cat.rawValue, isActive: filterCat == cat) {
                            filterCat = filterCat == cat ? nil : cat
                        }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 8)
            }

            if filtered.isEmpty {
                Spacer()
                NFEmptyState(icon: "archivebox.fill", title: "Storage Empty", subtitle: "Add production records to track storage")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { item in
                            StorageItemRow(item: item)
                                .contextMenu {
                                    Button(action: { editItem = item }) { Label("Edit", systemImage: "pencil") }
                                    Button(role: .destructive, action: { store.deleteStorageItem(item) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { store.deleteStorageItem(item) } label: {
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
        .sheet(isPresented: $showAdd) { AddStorageItemView() }
        .sheet(item: $editItem) { AddStorageItemView(editing: $0) }
    }
}

struct StorageItemRow: View {
    let item: StorageItem

    var statusColor: Color {
        if item.isExpired { return Color.nfDanger }
        if item.isExpiringSoon { return Color.nfWarning }
        return Color.nfGreen
    }
    var statusText: String {
        if item.isExpired { return "Expired" }
        if item.isExpiringSoon { return "Expiring Soon" }
        return "Good"
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(item.category.emoji)
                .font(.system(size: 28))
                .frame(width: 48, height: 48)
                .background(Color.nfYellow.opacity(0.15))
                .cornerRadius(14)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.category.rawValue).font(.nfHeadline()).foregroundColor(Color.nfText)
                    Spacer()
                    Text(String(format: "%.0f", item.quantity) + " " + item.unit)
                        .font(.nfTitle3()).foregroundColor(Color.nfText)
                }
                HStack(spacing: 6) {
                    Text("Added: " + item.dateAdded.formatted(date: .abbreviated, time: .omitted))
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    if let exp = item.expiryDate {
                        Text("• Exp: " + exp.formatted(date: .abbreviated, time: .omitted))
                            .font(.nfSmall()).foregroundColor(item.isExpiringSoon ? Color.nfWarning : Color.nfTextDim)
                    }
                }
                NFStatusBadge(text: statusText, color: statusColor)
            }
        }
        .padding(12)
        .nfCard()
    }
}

struct AddStorageItemView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: StorageItem? = nil

    @State private var category    = ProductionCategory.eggs
    @State private var quantity    = ""
    @State private var dateAdded   = Date()
    @State private var hasExpiry   = false
    @State private var expiryDate  = Date().addingTimeInterval(86400 * 21)
    @State private var notes       = ""
    @State private var showError   = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfBrown.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "archivebox.fill").font(.system(size: 34)).foregroundColor(Color.nfBrown)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            HStack(spacing: 10) {
                                ForEach(ProductionCategory.allCases) { cat in
                                    Button(action: { category = cat }) {
                                        VStack(spacing: 4) {
                                            Text(cat.emoji).font(.system(size: 22))
                                            Text(cat.rawValue).font(.nfSmall()).foregroundColor(Color.nfText)
                                        }
                                        .frame(maxWidth: .infinity).padding(.vertical, 8)
                                        .background(category == cat ? Color.nfYellow : Color.nfBgSoft)
                                        .cornerRadius(12)
                                    }
                                }
                            }
                        }

                        NFTextField(placeholder: "Quantity (\(category.unit))", text: $quantity, icon: "number", keyboardType: .decimalPad)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date Added").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $dateAdded, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        Toggle(isOn: $hasExpiry) {
                            Text("Set Expiry Date").font(.nfBody()).foregroundColor(Color.nfText)
                        }
                        .tint(Color.nfYellow)
                        .padding(.horizontal, 4)

                        if hasExpiry {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Expiry Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                DatePicker("", selection: $expiryDate, in: Date()..., displayedComponents: .date)
                                    .labelsHidden().datePickerStyle(.compact)
                                    .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                            }
                        }

                        NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text("Enter a valid quantity").font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton(editing != nil ? "Update Item" : "Save Item", icon: "checkmark") {
                        guard let qty = Double(quantity.replacingOccurrences(of: ",", with: ".")), qty > 0 else {
                            showError = true; return
                        }
                        if var item = editing {
                            item.category = category; item.quantity = qty; item.dateAdded = dateAdded
                            item.expiryDate = hasExpiry ? expiryDate : nil; item.notes = notes
                            store.updateStorageItem(item)
                        } else {
                            let item = StorageItem(category: category, quantity: qty, dateAdded: dateAdded,
                                                   expiryDate: hasExpiry ? expiryDate : nil, notes: notes)
                            store.addStorageItem(item)
                        }
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(editing != nil ? "Edit Item" : "Add Storage Item")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .onAppear {
            if let item = editing {
                category = item.category; quantity = String(format: "%.0f", item.quantity)
                dateAdded = item.dateAdded; hasExpiry = item.expiryDate != nil
                if let exp = item.expiryDate { expiryDate = exp }
                notes = item.notes
            }
        }
    }
}
