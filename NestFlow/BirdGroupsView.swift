import SwiftUI

struct BirdGroupsView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd    = false
    @State private var searchText = ""
    @State private var filterStatus: GroupStatus? = nil
    @State private var editGroup: BirdGroup? = nil

    var filtered: [BirdGroup] {
        store.birdGroups.filter { g in
            let matchSearch = searchText.isEmpty ||
                g.name.localizedCaseInsensitiveContains(searchText) ||
                g.birdType.rawValue.localizedCaseInsensitiveContains(searchText)
            let matchStatus = filterStatus == nil || g.status == filterStatus
            return matchSearch && matchStatus
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color.nfTextDim)
                TextField("Search groups…", text: $searchText)
                    .font(.nfBody())
                    .foregroundColor(Color.nfText)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill").foregroundColor(Color.nfTextDim)
                    }
                }
            }
            .padding(11)
            .background(Color.nfBgSoft)
            .cornerRadius(12)
            .padding(.horizontal, 16)
            .padding(.top, 10)

            // Filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isActive: filterStatus == nil) { filterStatus = nil }
                    ForEach(GroupStatus.allCases) { s in
                        FilterChip(title: s.rawValue, isActive: filterStatus == s, color: Color(hex: s.colorHex)) {
                            filterStatus = filterStatus == s ? nil : s
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            if filtered.isEmpty {
                Spacer()
                NFEmptyState(icon: "pawprint.fill", title: "No Groups Found", subtitle: "Add your first bird group to get started")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filtered) { group in
                            BirdGroupCard(group: group,
                                          coop: group.coopId.flatMap { id in store.coops.first { $0.id == id } })
                                .contextMenu {
                                    Button(action: { editGroup = group }) {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    Button(role: .destructive, action: { store.deleteGroup(group) }) {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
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
        .sheet(isPresented: $showAdd) { AddGroupView() }
        .sheet(item: $editGroup) { group in AddGroupView(editing: group) }
    }
}

struct BirdGroupCard: View {
    @EnvironmentObject var store: DataStore
    let group: BirdGroup
    let coop: Coop?

    var weekEggs: Double {
        let cal = Calendar.current
        return store.productionRecs.filter {
            $0.groupId == group.id && $0.category == .eggs &&
            cal.dateComponents([.day], from: $0.date, to: Date()).day ?? 99 < 7
        }.reduce(0) { $0 + $1.quantity }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(group.birdType.emoji)
                    .font(.system(size: 36))
                    .frame(width: 56, height: 56)
                    .background(Color.nfYellow.opacity(0.2))
                    .cornerRadius(16)

                VStack(alignment: .leading, spacing: 4) {
                    Text(group.name)
                        .font(.nfTitle3())
                        .foregroundColor(Color.nfText)
                    Text(group.birdType.rawValue)
                        .font(.nfCaption())
                        .foregroundColor(Color.nfTextDim)
                }

                Spacer()
                NFStatusBadge(text: group.status.rawValue, color: Color(hex: group.status.colorHex))
            }

            Divider().background(Color.nfDivider)

            HStack(spacing: 0) {
                InfoPill(icon: "pawprint.fill", value: "\(group.count)", label: "Birds")
                InfoPill(icon: "clock.fill", value: "\(group.ageWeeks)w", label: "Age")
                if let coop = coop {
                    InfoPill(icon: "house.fill", value: coop.name, label: "Coop")
                }
                InfoPill(icon: "tray.fill", value: String(format: "%.0f", weekEggs), label: "7d eggs")
            }

            if !group.notes.isEmpty {
                Text(group.notes)
                    .font(.nfSmall())
                    .foregroundColor(Color.nfTextDim)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .nfCard()
    }
}

struct InfoPill: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(Color.nfBrownLight)
            Text(value)
                .font(.nfCaption())
                .foregroundColor(Color.nfText)
            Text(label)
                .font(.nfSmall())
                .foregroundColor(Color.nfTextDim)
        }
        .frame(maxWidth: .infinity)
    }
}

struct FilterChip: View {
    let title: String
    let isActive: Bool
    var color: Color = Color.nfYellow
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.nfCaption())
                .foregroundColor(isActive ? Color.nfBrownDark : Color.nfTextDim)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isActive ? color : Color.nfBgSoft)
                .cornerRadius(20)
        }
    }
}
