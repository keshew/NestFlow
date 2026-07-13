import SwiftUI

struct AddRecordView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    @State private var groupId:   UUID? = nil
    @State private var date:      Date  = Date()
    @State private var quantity   = ""
    @State private var category   = ProductionCategory.eggs
    @State private var eggGrade: EggGrade? = nil
    @State private var notes      = ""
    @State private var showError  = false
    @State private var errorMsg   = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "plus.circle.fill").font(.system(size: 36)).foregroundColor(Color.nfYellow)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        // Category
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            HStack(spacing: 10) {
                                ForEach(ProductionCategory.allCases) { cat in
                                    Button(action: { category = cat; if cat != .eggs { eggGrade = nil } }) {
                                        VStack(spacing: 4) {
                                            Text(cat.emoji).font(.system(size: 24))
                                            Text(cat.rawValue).font(.nfSmall()).foregroundColor(Color.nfText)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(category == cat ? Color.nfYellow : Color.nfBgSoft)
                                        .cornerRadius(12)
                                    }
                                }
                            }
                        }

                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Quantity (\(category.unit))").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                NFTextField(placeholder: "e.g. 120", text: $quantity, icon: "number", keyboardType: .decimalPad)
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Date").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .labelsHidden()
                                    .datePickerStyle(.compact)
                                    .padding(10)
                                    .background(Color.nfBgLight)
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                            }
                        }

                        // Group picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Bird Group").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    Button(action: { groupId = nil }) {
                                        Text("Any group")
                                            .font(.nfCaption())
                                            .foregroundColor(groupId == nil ? Color.nfBrownDark : Color.nfTextDim)
                                            .padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(groupId == nil ? Color.nfYellow : Color.nfBgSoft)
                                            .cornerRadius(20)
                                    }
                                    ForEach(store.birdGroups) { g in
                                        Button(action: { groupId = g.id }) {
                                            HStack(spacing: 4) {
                                                Text(g.birdType.emoji)
                                                Text(g.name)
                                                    .font(.nfCaption())
                                                    .foregroundColor(groupId == g.id ? Color.nfBrownDark : Color.nfTextDim)
                                            }
                                            .padding(.horizontal, 12).padding(.vertical, 7)
                                            .background(groupId == g.id ? Color.nfYellow : Color.nfBgSoft)
                                            .cornerRadius(20)
                                        }
                                    }
                                }
                            }
                        }

                        // Egg grade (only for eggs)
                        if category == .eggs {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Egg Grade (optional)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                HStack(spacing: 8) {
                                    Button(action: { eggGrade = nil }) {
                                        Text("None")
                                            .font(.nfSmall()).foregroundColor(eggGrade == nil ? Color.nfBrownDark : Color.nfTextDim)
                                            .padding(.horizontal, 10).padding(.vertical, 6)
                                            .background(eggGrade == nil ? Color.nfYellow : Color.nfBgSoft)
                                            .cornerRadius(16)
                                    }
                                    ForEach(EggGrade.allCases) { g in
                                        Button(action: { eggGrade = g }) {
                                            Text(g.rawValue)
                                                .font(.nfSmall())
                                                .foregroundColor(eggGrade == g ? Color(hex: g.colorHex) : Color.nfTextDim)
                                                .padding(.horizontal, 10).padding(.vertical, 6)
                                                .background(eggGrade == g ? Color(hex: g.colorHex).opacity(0.2) : Color.nfBgSoft)
                                                .cornerRadius(16)
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ZStack(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Optional notes…").font(.nfBody()).foregroundColor(Color.nfTextDim)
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
                        Text(errorMsg).font(.nfCaption()).foregroundColor(Color.nfDanger).padding(.horizontal, 20)
                    }

                    NFPrimaryButton("Save Record", icon: "checkmark") { saveRecord() }
                        .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Add Record")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
    }

    private func saveRecord() {
        showError = false
        guard let qty = Double(quantity.replacingOccurrences(of: ",", with: ".")), qty > 0 else {
            errorMsg = "Enter a valid quantity."; showError = true; return
        }
        let rec = ProductionRecord(groupId: groupId, date: date, quantity: qty,
                                   category: category, eggGrade: eggGrade, notes: notes)
        store.addRecord(rec)
        dismiss.wrappedValue.dismiss()
    }
}
