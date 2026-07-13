import SwiftUI

struct AlertsView: View {
    @EnvironmentObject var store: DataStore
    @State private var filterType: AlertType? = nil
    @State private var showResolved = false

    var displayed: [FarmAlert] {
        store.alerts
            .filter { a in
                let typeMatch = filterType == nil || a.type == filterType
                let resolvedMatch = showResolved || !a.isResolved
                return typeMatch && resolvedMatch
            }
            .sorted { $0.date > $1.date }
    }

    var activeCount: Int { store.activeAlerts().count }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                if activeCount > 0 {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(Color.nfDanger)
                        Text("\(activeCount) active alert\(activeCount == 1 ? "" : "s")")
                            .font(.nfBody()).foregroundColor(Color.nfText)
                        Spacer()
                        Button(action: {
                            withAnimation { showResolved.toggle() }
                        }) {
                            Text(showResolved ? "Hide Resolved" : "Show Resolved")
                                .font(.nfCaption()).foregroundColor(Color.nfBrown)
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Color.nfDanger.opacity(0.1))
                }

                // Type filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isActive: filterType == nil) { filterType = nil }
                        ForEach(AlertType.allCases) { t in
                            FilterChip(title: t.emoji + " " + t.rawValue, isActive: filterType == t,
                                       color: Color(hex: t.colorHex)) { filterType = filterType == t ? nil : t }
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 8)
                }

                if displayed.isEmpty {
                    Spacer()
                    NFEmptyState(icon: "checkmark.shield.fill", title: "All Clear!", subtitle: "No alerts to show right now")
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(displayed) { alert in
                                AlertCard(alert: alert)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Alerts")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing:
                Button(action: {
                    store.generateAlerts()
                }) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .foregroundColor(Color.nfBrown)
                        .font(.system(size: 20))
                }
            )
        }
    }
}

struct AlertCard: View {
    @EnvironmentObject var store: DataStore
    let alert: FarmAlert
    @State private var showSnooze = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(alert.type.emoji).font(.system(size: 24))
                VStack(alignment: .leading, spacing: 2) {
                    Text(alert.title).font(.nfHeadline())
                        .foregroundColor(alert.isResolved ? Color.nfTextDim : Color.nfText)
                    Text(alert.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                }
                Spacer()
                if alert.isResolved {
                    NFStatusBadge(text: "Resolved", color: Color.nfGreen)
                } else {
                    NFStatusBadge(text: alert.type.rawValue, color: Color(hex: alert.type.colorHex))
                }
            }

            Text(alert.message)
                .font(.nfBody()).foregroundColor(Color.nfTextSec).lineLimit(3)

            if let snooze = alert.snoozedUntil, !alert.isResolved {
                Label("Snoozed until " + snooze.formatted(date: .abbreviated, time: .shortened),
                      systemImage: "alarm.fill")
                    .font(.nfSmall()).foregroundColor(Color.nfBrownLight)
            }

            if !alert.isResolved {
                HStack(spacing: 10) {
                    Button(action: {
                        withAnimation(.spring()) { store.resolveAlert(alert) }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Resolve")
                        }
                        .font(.nfCaption())
                        .foregroundColor(Color.nfGreenAct)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.nfGreen.opacity(0.15))
                        .cornerRadius(20)
                    }

                    Button(action: { showSnooze = true }) {
                        HStack(spacing: 6) {
                            Image(systemName: "alarm.fill")
                            Text("Snooze")
                        }
                        .font(.nfCaption())
                        .foregroundColor(Color.nfBrownLight)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Color.nfBgSoft)
                        .cornerRadius(20)
                    }
                    .actionSheet(isPresented: $showSnooze) {
                        ActionSheet(title: Text("Snooze Alert"),
                                    message: Text("How long to snooze?"),
                                    buttons: [
                                        .default(Text("1 Hour"))    { store.snoozeAlert(alert, hours: 1)  },
                                        .default(Text("4 Hours"))   { store.snoozeAlert(alert, hours: 4)  },
                                        .default(Text("24 Hours"))  { store.snoozeAlert(alert, hours: 24) },
                                        .cancel()
                                    ])
                    }
                }
            }
        }
        .padding(14)
        .nfCard()
        .opacity(alert.isResolved ? 0.6 : 1.0)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(!alert.isResolved ? Color(hex: alert.type.colorHex).opacity(0.3) : Color.clear, lineWidth: 1.5)
        )
    }
}
