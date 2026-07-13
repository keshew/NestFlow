import SwiftUI

struct SortingView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd = false

    var totalPremium: Int  { store.sortedBatches.reduce(0) { $0 + $1.premium } }
    var totalFirst:   Int  { store.sortedBatches.reduce(0) { $0 + $1.first   } }
    var totalSecond:  Int  { store.sortedBatches.reduce(0) { $0 + $1.second  } }
    var totalCracked: Int  { store.sortedBatches.reduce(0) { $0 + $1.cracked } }
    var grandTotal:   Int  { totalPremium + totalFirst + totalSecond + totalCracked }

    var body: some View {
        VStack(spacing: 0) {
            // Summary
            VStack(spacing: 12) {
                Text("Sorted Eggs Overview")
                    .font(.nfTitle3()).foregroundColor(Color.nfText)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                    GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    SortGradeCard(grade: "Premium", count: totalPremium, colorHex: "FACC15")
                    SortGradeCard(grade: "First",   count: totalFirst,   colorHex: "22C55E")
                    SortGradeCard(grade: "Second",  count: totalSecond,  colorHex: "F97316")
                    SortGradeCard(grade: "Cracked", count: totalCracked, colorHex: "EF4444")
                }
            }
            .padding(16)
            .background(Color.nfBgSoft)

            if store.sortedBatches.isEmpty {
                Spacer()
                NFEmptyState(icon: "tray.2.fill", title: "No Sorted Batches", subtitle: "Record your sorted egg batches here")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(store.sortedBatches) { batch in
                            SortedBatchRow(batch: batch)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { store.deleteSortedBatch(batch) } label: {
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
        .sheet(isPresented: $showAdd) { AddSortedBatchView() }
    }
}

struct SortGradeCard: View {
    let grade: String
    let count: Int
    let colorHex: String

    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.nfTitle3())
                .foregroundColor(Color(hex: colorHex))
            Text(grade)
                .font(.nfSmall())
                .foregroundColor(Color.nfTextDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(hex: colorHex).opacity(0.12))
        .cornerRadius(12)
    }
}

struct SortedBatchRow: View {
    let batch: SortedBatch

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Batch — \(batch.total) eggs")
                    .font(.nfHeadline()).foregroundColor(Color.nfText)
                Spacer()
                Text(batch.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.nfSmall()).foregroundColor(Color.nfTextDim)
            }
            HStack(spacing: 12) {
                SortBatchPill(label: "Premium", count: batch.premium, colorHex: "FACC15")
                SortBatchPill(label: "First",   count: batch.first,   colorHex: "22C55E")
                SortBatchPill(label: "Second",  count: batch.second,  colorHex: "F97316")
                SortBatchPill(label: "Cracked", count: batch.cracked, colorHex: "EF4444")
            }
            if !batch.notes.isEmpty {
                Text(batch.notes).font(.nfSmall()).foregroundColor(Color.nfTextDim)
            }
        }
        .padding(14)
        .nfCard()
    }
}

struct SortBatchPill: View {
    let label: String
    let count: Int
    let colorHex: String

    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)").font(.nfCaption()).foregroundColor(Color(hex: colorHex))
            Text(label).font(.nfSmall()).foregroundColor(Color.nfTextDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(Color(hex: colorHex).opacity(0.1))
        .cornerRadius(8)
    }
}

struct AddSortedBatchView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    @State private var premium   = ""
    @State private var first     = ""
    @State private var second    = ""
    @State private var cracked   = ""
    @State private var date      = Date()
    @State private var notes     = ""
    @State private var showError = false

    private var computedTotal: Int {
        (Int(premium) ?? 0) + (Int(first) ?? 0) + (Int(second) ?? 0) + (Int(cracked) ?? 0)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    batchHeader
                    batchForm
                        .padding(.horizontal, 20)
                    if showError {
                        Text("Enter at least one value")
                            .font(.nfCaption()).foregroundColor(Color.nfDanger)
                            .padding(.horizontal, 20)
                    }
                    NFPrimaryButton("Save Batch", icon: "checkmark") { saveBatch() }
                        .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Add Sorted Batch")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
    }

    private var batchHeader: some View {
        ZStack {
            Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
            Image(systemName: "tray.2.fill")
                .font(.system(size: 36))
                .foregroundColor(Color.nfYellow)
        }
        .padding(.top, 20)
    }

    private var batchForm: some View {
        VStack(spacing: 16) {
            DatePicker("Date", selection: $date, displayedComponents: .date)
                .font(.nfBody())
                .foregroundColor(Color.nfText)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.nfBgLight)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                NFTextField(placeholder: "Premium", text: $premium, icon: "star.fill", keyboardType: .numberPad)
                NFTextField(placeholder: "First",   text: $first,   icon: "checkmark.circle.fill", keyboardType: .numberPad)
                NFTextField(placeholder: "Second",  text: $second,  icon: "minus.circle.fill", keyboardType: .numberPad)
                NFTextField(placeholder: "Cracked", text: $cracked, icon: "xmark.circle.fill", keyboardType: .numberPad)
            }

            HStack {
                Text("Total:").font(.nfHeadline()).foregroundColor(Color.nfText)
                Spacer()
                Text("\(computedTotal) eggs").font(.nfHeadline()).foregroundColor(Color.nfBrown)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.nfBgSoft)
            .cornerRadius(12)

            NFTextField(placeholder: "Notes (optional)", text: $notes, icon: "note.text")
        }
    }

    private func saveBatch() {
        guard computedTotal > 0 else { showError = true; return }
        showError = false
        let batch = SortedBatch(
            recordId: UUID(),
            date:    date,
            premium: Int(premium) ?? 0,
            first:   Int(first)   ?? 0,
            second:  Int(second)  ?? 0,
            cracked: Int(cracked) ?? 0,
            notes:   notes
        )
        store.addSortedBatch(batch)
        dismiss.wrappedValue.dismiss()
    }
}
