import SwiftUI

struct CoopsView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd  = false
    @State private var editCoop: Coop? = nil

    var body: some View {
        VStack(spacing: 0) {
            if store.coops.isEmpty {
                Spacer()
                NFEmptyState(icon: "house.fill", title: "No Coops", subtitle: "Add your first coop to organize your flock")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(store.coops) { coop in
                            CoopCard(coop: coop, occupancy: store.occupancy(of: coop))
                                .contextMenu {
                                    Button(action: { editCoop = coop }) {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    Button(role: .destructive, action: { store.deleteCoop(coop) }) {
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
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(Color.nfBrown)
                        .font(.system(size: 22))
                }
            }
        }
        .sheet(isPresented: $showAdd)  { AddCoopView() }
        .sheet(item: $editCoop)        { AddCoopView(editing: $0) }
    }
}

struct CoopCard: View {
    let coop: Coop
    let occupancy: Int

    var occupancyPct: Double {
        coop.capacity > 0 ? Double(min(occupancy, coop.capacity)) / Double(coop.capacity) : 0
    }
    var occupancyColor: Color {
        if occupancyPct > 0.9 { return Color.nfDanger }
        if occupancyPct > 0.7 { return Color.nfWarning }
        return Color.nfGreen
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.nfBrown.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: "house.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color.nfBrown)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(coop.name).font(.nfTitle3()).foregroundColor(Color.nfText)
                    Text("Capacity: \(coop.capacity)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                }
                Spacer()
                NFStatusBadge(text: coop.condition.rawValue, color: Color(hex: coop.condition.colorHex))
            }

            // Occupancy bar
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Occupied: \(occupancy) / \(coop.capacity)")
                        .font(.nfCaption())
                        .foregroundColor(Color.nfTextSec)
                    Spacer()
                    Text(String(format: "%.0f%%", occupancyPct * 100))
                        .font(.nfCaption())
                        .foregroundColor(occupancyColor)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.nfDivider)
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(occupancyColor)
                            .frame(width: geo.size.width * occupancyPct, height: 8)
                    }
                }
                .frame(height: 8)
            }

            if !coop.notes.isEmpty {
                Text(coop.notes).font(.nfSmall()).foregroundColor(Color.nfTextDim).lineLimit(2)
            }
        }
        .padding(16)
        .nfCard()
    }
}

struct AddCoopView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: Coop? = nil

    @State private var name      = ""
    @State private var capacity  = ""
    @State private var condition = CoopCondition.good
    @State private var notes     = ""
    @State private var showError = false
    @State private var errorMsg  = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.nfBrown.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "house.fill").font(.system(size: 36)).foregroundColor(Color.nfBrown)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        NFTextField(placeholder: "Coop Name (e.g. Coop A)", text: $name, icon: "house")
                        NFTextField(placeholder: "Capacity (e.g. 200)", text: $capacity, icon: "number", keyboardType: .numberPad)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Condition").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            HStack(spacing: 8) {
                                ForEach(CoopCondition.allCases) { c in
                                    Button(action: { condition = c }) {
                                        Text(c.rawValue)
                                            .font(.nfSmall())
                                            .foregroundColor(condition == c ? Color(hex: c.colorHex) : Color.nfTextDim)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(condition == c ? Color(hex: c.colorHex).opacity(0.2) : Color.nfBgSoft)
                                            .cornerRadius(20)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ZStack(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Any notes about this coop…")
                                        .font(.nfBody()).foregroundColor(Color.nfTextDim)
                                        .padding(.horizontal, 16).padding(.vertical, 14)
                                }
                                TextEditor(text: $notes)
                                    .font(.nfBody()).foregroundColor(Color.nfText)
                                    .frame(minHeight: 80)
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

                    NFPrimaryButton(editing != nil ? "Update Coop" : "Save Coop", icon: "checkmark") {
                        guard !name.isEmpty else { errorMsg = "Enter coop name."; showError = true; return }
                        guard let cap = Int(capacity), cap > 0 else { errorMsg = "Enter valid capacity."; showError = true; return }
                        if var c = editing {
                            c.name = name; c.capacity = cap; c.condition = condition; c.notes = notes
                            store.updateCoop(c)
                        } else {
                            store.addCoop(Coop(name: name, capacity: cap, condition: condition, notes: notes))
                        }
                        dismiss.wrappedValue.dismiss()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(editing != nil ? "Edit Coop" : "Add Coop")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }.foregroundColor(Color.nfBrown))
        }
        .onAppear {
            if let c = editing { name = c.name; capacity = "\(c.capacity)"; condition = c.condition; notes = c.notes }
        }
    }
}
