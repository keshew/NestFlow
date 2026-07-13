import SwiftUI

struct AddGroupView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.presentationMode) var dismiss

    var editing: BirdGroup? = nil

    @State private var name      = ""
    @State private var birdType  = BirdType.chicken
    @State private var count     = ""
    @State private var ageWeeks  = ""
    @State private var coopId: UUID? = nil
    @State private var notes     = ""
    @State private var status    = GroupStatus.healthy
    @State private var showError = false
    @State private var errorMsg  = ""
    @State private var saved     = false

    var isEditing: Bool { editing != nil }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Illustration
                    ZStack {
                        Circle().fill(Color.nfYellow.opacity(0.15)).frame(width: 80, height: 80)
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 38))
                            .foregroundColor(Color.nfYellow)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 14) {
                        NFTextField(placeholder: "Group Name (e.g. Laying Hens)", text: $name, icon: "bird")

                        // Bird type picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Bird Type").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(BirdType.allCases) { type in
                                        Button(action: { birdType = type }) {
                                            VStack(spacing: 4) {
                                                Text(type.emoji).font(.system(size: 22))
                                                Text(type.rawValue).font(.nfSmall()).foregroundColor(Color.nfText)
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(birdType == type ? Color.nfYellow : Color.nfBgSoft)
                                            .cornerRadius(12)
                                        }
                                    }
                                }
                            }
                        }

                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Count").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                NFTextField(placeholder: "e.g. 100", text: $count, icon: "number", keyboardType: .numberPad)
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Age (weeks)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                                NFTextField(placeholder: "e.g. 24", text: $ageWeeks, icon: "clock", keyboardType: .numberPad)
                            }
                        }

                        // Coop picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Assign to Coop (optional)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            if store.coops.isEmpty {
                                Text("No coops yet – add one in the Coops section")
                                    .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        Button(action: { coopId = nil }) {
                                            Text("None")
                                                .font(.nfCaption())
                                                .foregroundColor(coopId == nil ? Color.nfBrownDark : Color.nfTextDim)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(coopId == nil ? Color.nfYellow : Color.nfBgSoft)
                                                .cornerRadius(20)
                                        }
                                        ForEach(store.coops) { coop in
                                            Button(action: { coopId = coop.id }) {
                                                Text(coop.name)
                                                    .font(.nfCaption())
                                                    .foregroundColor(coopId == coop.id ? Color.nfBrownDark : Color.nfTextDim)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 7)
                                                    .background(coopId == coop.id ? Color.nfYellow : Color.nfBgSoft)
                                                    .cornerRadius(20)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Status picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Status").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            HStack(spacing: 8) {
                                ForEach(GroupStatus.allCases) { s in
                                    Button(action: { status = s }) {
                                        Text(s.rawValue)
                                            .font(.nfSmall())
                                            .foregroundColor(status == s ? Color(hex: s.colorHex) : Color.nfTextDim)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(status == s ? Color(hex: s.colorHex).opacity(0.2) : Color.nfBgSoft)
                                            .cornerRadius(20)
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes (optional)").font(.nfCaption()).foregroundColor(Color.nfTextDim)
                            ZStack(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("Any additional notes…")
                                        .font(.nfBody())
                                        .foregroundColor(Color.nfTextDim)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                }
                                TextEditor(text: $notes)
                                    .font(.nfBody())
                                    .foregroundColor(Color.nfText)
                                    .frame(minHeight: 80)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                            }
                            .background(Color.nfBgLight)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.nfDivider, lineWidth: 1.5))
                        }
                    }
                    .padding(.horizontal, 20)

                    if showError {
                        Text(errorMsg)
                            .font(.nfCaption())
                            .foregroundColor(Color.nfDanger)
                            .padding(.horizontal, 20)
                    }

                    NFPrimaryButton(isEditing ? "Update Group" : "Save Group", icon: "checkmark") {
                        saveGroup()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle(isEditing ? "Edit Group" : "Add Group")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button("Cancel") { dismiss.wrappedValue.dismiss() }
                .foregroundColor(Color.nfBrown))
        }
        .onAppear { populateIfEditing() }
    }

    private func populateIfEditing() {
        guard let g = editing else { return }
        name     = g.name
        birdType = g.birdType
        count    = "\(g.count)"
        ageWeeks = "\(g.ageWeeks)"
        coopId   = g.coopId
        notes    = g.notes
        status   = g.status
    }

    private func saveGroup() {
        showError = false
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMsg = "Please enter a group name."
            showError = true; return
        }
        guard let countInt = Int(count), countInt > 0 else {
            errorMsg = "Please enter a valid count."
            showError = true; return
        }
        let ageInt = Int(ageWeeks) ?? 0
        if var g = editing {
            g.name = name; g.birdType = birdType; g.count = countInt
            g.ageWeeks = ageInt; g.coopId = coopId; g.notes = notes; g.status = status
            store.updateGroup(g)
        } else {
            let g = BirdGroup(name: name, birdType: birdType, count: countInt,
                              ageWeeks: ageInt, coopId: coopId, notes: notes, status: status)
            store.addGroup(g)
        }
        dismiss.wrappedValue.dismiss()
    }
}
