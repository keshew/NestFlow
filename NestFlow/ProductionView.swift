import SwiftUI

struct ProductionView: View {
    @EnvironmentObject var store: DataStore
    @State private var showAdd      = false
    @State private var filterCat: ProductionCategory? = nil
    @State private var searchGroup  = ""

    var filtered: [ProductionRecord] {
        store.productionRecs.filter {
            (filterCat == nil || $0.category == filterCat)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Summary bar
            HStack(spacing: 0) {
                ProductionSummaryPill(emoji: "🥚", value: String(format: "%.0f", store.todayProduction()), label: "Today")
                    .frame(maxWidth: .infinity)
                Divider().frame(height: 36).background(Color.nfDivider)
                ProductionSummaryPill(emoji: "📦", value: String(format: "%.0f", store.totalStorage(for: .eggs)), label: "In Storage")
                    .frame(maxWidth: .infinity)
                Divider().frame(height: 36).background(Color.nfDivider)
                ProductionSummaryPill(emoji: "🍗", value: String(format: "%.1f", store.totalStorage(for: .meat)), label: "Meat kg")
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 10)
            .background(Color.nfBgSoft)

            // Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isActive: filterCat == nil) { filterCat = nil }
                    ForEach(ProductionCategory.allCases) { cat in
                        FilterChip(title: cat.emoji + " " + cat.rawValue, isActive: filterCat == cat) {
                            filterCat = filterCat == cat ? nil : cat
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            if filtered.isEmpty {
                Spacer()
                NFEmptyState(icon: "tray.fill", title: "No Records", subtitle: "Tap + to log today's production")
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { rec in
                            ProductionRecordRow(record: rec,
                                               groupName: rec.groupId.flatMap { id in store.birdGroups.first { $0.id == id }?.name })
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        store.deleteRecord(rec)
                                    } label: { Label("Delete", systemImage: "trash") }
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
        .sheet(isPresented: $showAdd) { AddRecordView() }
    }
}

struct ProductionSummaryPill: View {
    let emoji: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(emoji).font(.system(size: 18))
            Text(value).font(.nfTitle3()).foregroundColor(Color.nfText)
            Text(label).font(.nfSmall()).foregroundColor(Color.nfTextDim)
        }
        .padding(.vertical, 6)
    }
}

struct ProductionRecordRow: View {
    let record: ProductionRecord
    let groupName: String?

    var body: some View {
        HStack(spacing: 12) {
            Text(record.category.emoji)
                .font(.system(size: 28))
                .frame(width: 48, height: 48)
                .background(Color.nfYellow.opacity(0.15))
                .cornerRadius(14)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(String(format: "%.0f", record.quantity))
                        .font(.nfTitle3())
                        .foregroundColor(Color.nfText)
                    Text(record.category.unit)
                        .font(.nfCaption())
                        .foregroundColor(Color.nfTextDim)
                }
                HStack(spacing: 6) {
                    if let gn = groupName {
                        Text(gn).font(.nfSmall()).foregroundColor(Color.nfBrownLight)
                        Text("•").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                    }
                    Text(record.date.formatted(date: .abbreviated, time: .omitted))
                        .font(.nfSmall())
                        .foregroundColor(Color.nfTextDim)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                NFStatusBadge(text: record.category.rawValue, color: Color.nfBrown)
                if let grade = record.eggGrade {
                    NFStatusBadge(text: grade.rawValue, color: Color(hex: grade.colorHex))
                }
            }
        }
        .padding(12)
        .nfCard()
    }
}
