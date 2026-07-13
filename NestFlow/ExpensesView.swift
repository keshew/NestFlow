import SwiftUI

struct ExpensesView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd   = false
    @State private var editExp: Expense? = nil
    @State private var filterCat: ExpenseCategory? = nil

    var filtered: [Expense] {
        store.expenses.filter { filterCat == nil || $0.category == filterCat }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Total
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Total Expenses").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                    Text("$\(String(format: "%.2f", store.totalExpenses()))")
                        .font(.nfTitle2()).foregroundColor(Color.nfDanger)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("This Month").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                    Text("$\(String(format: "%.2f", store.monthExpenses()))")
                        .font(.nfTitle3()).foregroundColor(Color.nfOrange)
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .background(Color.nfBgSoft)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isActive: filterCat == nil) { filterCat = nil }
                    ForEach(ExpenseCategory.allCases) { cat in
                        FilterChip(title: cat.emoji + " " + cat.rawValue, isActive: filterCat == cat,
                                   color: Color.nfOrange) { filterCat = filterCat == cat ? nil : cat }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 8)
            }

            if filtered.isEmpty {
                Spacer()
                NFEmptyState(icon: "creditcard.fill", title: "No Expenses", subtitle: "Track your farm expenses here")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { exp in
                            ExpenseRow(expense: exp)
                                .contextMenu {
                                    Button(action: { editExp = exp }) { Label("Edit", systemImage: "pencil") }
                                    Button(role: .destructive, action: { store.deleteExpense(exp) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { store.deleteExpense(exp) } label: {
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
        .sheet(isPresented: $showAdd) { AddExpenseView() }
        .sheet(item: $editExp) { AddExpenseView(editing: $0) }
    }
}

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            Text(expense.category.emoji)
                .font(.system(size: 28))
                .frame(width: 48, height: 48)
                .background(Color.nfOrange.opacity(0.15))
                .cornerRadius(14)
            VStack(alignment: .leading, spacing: 3) {
                Text(expense.category.rawValue).font(.nfHeadline()).foregroundColor(Color.nfText)
                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                if !expense.notes.isEmpty {
                    Text(expense.notes).font(.nfSmall()).foregroundColor(Color.nfTextDim).lineLimit(1)
                }
            }
            Spacer()
            Text("$\(String(format: "%.2f", expense.amount))")
                .font(.nfTitle3()).foregroundColor(Color.nfDanger)
        }
        .padding(12)
        .nfCard()
    }
}

struct AddExpenseView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: Expense? = nil

    @State private var category  = ExpenseCategory.feed
    @State private var amount    = ""
    @State private var date      = Date()
    @State private var notes     = ""
    @State private var showError = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfOrange.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "creditcard.fill").font(.system(size: 34)).foregroundColor(Color.nfOrange)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                                GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(ExpenseCategory.allCases) { cat in
                                    Button(action: { category = cat }) {
                                        VStack(spacing: 4) {
                                            Text(cat.emoji).font(.system(size: 20))
                                            Text(cat.rawValue).font(.nfSmall()).foregroundColor(Color.nfText).lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity).padding(.vertical, 8)
                                        .background(category == cat ? Color.nfOrange.opacity(0.2) : Color.nfBgSoft)
                                        .cornerRadius(10)
                                    }
                                }
                            }
                        }

                        NFTextField(placeholder: "Amount ($)", text: $amount, icon: "dollarsign.circle", keyboardType: .decimalPad)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden().datePickerStyle(.compact)
                                .padding(10).background(Color.nfBgLight).cornerRadius(12)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }

                        NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text("Enter a valid amount").font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton(editing != nil ? "Update Expense" : "Save Expense",
                                    icon: "checkmark", color: Color.nfOrange) {
                        guard let amt = Double(amount.replacingOccurrences(of: ",", with: ".")), amt > 0 else {
                            showError = true; return
                        }
                        if var e = editing {
                            e.category = category; e.amount = amt; e.date = date; e.notes = notes
                            store.updateExpense(e)
                        } else {
                            store.addExpense(Expense(category: category, amount: amt, date: date, notes: notes))
                        }
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(editing != nil ? "Edit Expense" : "Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .onAppear {
            if let e = editing { category = e.category; amount = String(format: "%.2f", e.amount); date = e.date; notes = e.notes }
        }
    }
}
