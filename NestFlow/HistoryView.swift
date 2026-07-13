import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: DataStore
    @State private var filterAction: HistoryAction? = nil
    @State private var searchText = ""

    var filtered: [HistoryEntry] {
        store.history.filter { e in
            let matchAction = filterAction == nil || e.action == filterAction
            let matchSearch = searchText.isEmpty ||
                e.entityName.localizedCaseInsensitiveContains(searchText) ||
                e.entityType.localizedCaseInsensitiveContains(searchText)
            return matchAction && matchSearch
        }
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(Color.nfTextDim)
                    TextField("Search history…", text: $searchText)
                        .font(.nfBody()).foregroundColor(Color.nfText)
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill").foregroundColor(Color.nfTextDim)
                        }
                    }
                }
                .padding(11).background(Color.nfBgSoft).cornerRadius(12)
                .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)

                // Filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isActive: filterAction == nil) { filterAction = nil }
                        FilterChip(title: "✅ Created",   isActive: filterAction == .created,   color: Color.nfGreen)   { filterAction = filterAction == .created   ? nil : .created   }
                        FilterChip(title: "✏️ Updated",   isActive: filterAction == .updated,   color: Color.nfYellow)  { filterAction = filterAction == .updated   ? nil : .updated   }
                        FilterChip(title: "🏁 Completed", isActive: filterAction == .completed, color: Color.nfBrown)   { filterAction = filterAction == .completed ? nil : .completed }
                        FilterChip(title: "🗑 Deleted",   isActive: filterAction == .deleted,   color: Color.nfDanger)  { filterAction = filterAction == .deleted   ? nil : .deleted   }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 8)
                }

                if filtered.isEmpty {
                    Spacer()
                    NFEmptyState(icon: "clock.arrow.circlepath", title: "No History", subtitle: "Your actions will appear here")
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(filtered) { entry in
                                HistoryRow(entry: entry)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct HistoryRow: View {
    let entry: HistoryEntry

    var actionColor: Color {
        switch entry.action {
        case .created:   return Color.nfGreen
        case .updated:   return Color.nfYellowAct
        case .completed: return Color.nfBrown
        case .deleted:   return Color.nfDanger
        }
    }

    var actionIcon: String {
        switch entry.action {
        case .created:   return "plus.circle.fill"
        case .updated:   return "pencil.circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .deleted:   return "trash.circle.fill"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(actionColor.opacity(0.2)).frame(width: 40, height: 40)
                Image(systemName: actionIcon).font(.system(size: 18)).foregroundColor(actionColor)
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(entry.action.rawValue)
                        .font(.nfSmall())
                        .foregroundColor(actionColor)
                        .padding(.horizontal, 7).padding(.vertical, 2)
                        .background(actionColor.opacity(0.12)).cornerRadius(6)
                    Text(entry.entityType).font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
                Text(entry.entityName).font(.nfBody()).foregroundColor(Color.nfText)
                if !entry.details.isEmpty {
                    Text(entry.details).font(.nfSmall()).foregroundColor(Color.nfTextDim).lineLimit(1)
                }
            }
            Spacer()
            Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                .multilineTextAlignment(.trailing)
        }
        .padding(10)
        .nfCard()
    }
}
