import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appVM: AppViewModel
    @EnvironmentObject var store: DataStore

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill",       "Dashboard"),
        ("pawprint.fill",    "Flock"),
        ("cart.fill",        "Market"),
        ("chart.bar.fill",   "Finance"),
        ("ellipsis.circle.fill", "More"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            // Page content
            Group {
                switch appVM.activeTab {
                case 0: DashboardView()
                case 1: FlockTabView()
                case 2: MarketTabView()
                case 3: FinanceTabView()
                default: MoreTabView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 72)

            // Custom tab bar
            NFTabBar(tabs: tabs, selected: $appVM.activeTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar
struct NFTabBar: View {
    let tabs: [(icon: String, label: String)]
    @Binding var selected: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                Button(action: {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        selected = i
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[i].icon)
                            .font(.system(size: 22, weight: selected == i ? .bold : .regular))
                            .foregroundColor(selected == i ? Color.nfYellowAct : Color.nfTextDim)
                            .scaleEffect(selected == i ? 1.15 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selected)
                        Text(tabs[i].label)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(selected == i ? Color.nfYellowAct : Color.nfTextDim)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        Group {
                            if selected == i {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.nfYellow.opacity(0.15))
                                    .padding(.horizontal, 4)
                            }
                        }
                    )
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, max((UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first?.safeAreaInsets.bottom ?? 0, 8))
        .background(
            Color.white
                .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: -4)
        )
    }
}

// MARK: - Flock Tab
struct FlockTabView: View {
    @State private var section: Int = 0
    private let sections = ["Production", "Birds", "Coops", "Sorting", "Storage"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Sub tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sections.indices, id: \.self) { i in
                            Button(action: { withAnimation { section = i } }) {
                                Text(sections[i])
                                    .font(.nfCaption())
                                    .foregroundColor(section == i ? Color.nfBrownDark : Color.nfTextDim)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(section == i ? Color.nfYellow : Color.nfBgSoft)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .background(Color.nfBg)

                Divider().background(Color.nfDivider)

                Group {
                    switch section {
                    case 0: ProductionView()
                    case 1: BirdGroupsView()
                    case 2: CoopsView()
                    case 3: SortingView()
                    default: StorageView()
                    }
                }
            }
            .navigationTitle("Flock")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.nfBg.ignoresSafeArea())
        }
    }
}

// MARK: - Market Tab
struct MarketTabView: View {
    @State private var section: Int = 0
    private let sections = ["Orders", "Sales", "Customers"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sections.indices, id: \.self) { i in
                            Button(action: { withAnimation { section = i } }) {
                                Text(sections[i])
                                    .font(.nfCaption())
                                    .foregroundColor(section == i ? Color.nfBrownDark : Color.nfTextDim)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(section == i ? Color.nfYellow : Color.nfBgSoft)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .background(Color.nfBg)
                Divider().background(Color.nfDivider)
                Group {
                    switch section {
                    case 0: OrdersView()
                    case 1: SalesView()
                    default: CustomersView()
                    }
                }
            }
            .navigationTitle("Market")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.nfBg.ignoresSafeArea())
        }
    }
}

// MARK: - Finance Tab
struct FinanceTabView: View {
    @State private var section: Int = 0
    private let sections = ["Overview", "Expenses"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sections.indices, id: \.self) { i in
                            Button(action: { withAnimation { section = i } }) {
                                Text(sections[i])
                                    .font(.nfCaption())
                                    .foregroundColor(section == i ? Color.nfBrownDark : Color.nfTextDim)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(section == i ? Color.nfYellow : Color.nfBgSoft)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .background(Color.nfBg)
                Divider().background(Color.nfDivider)
                if section == 0 { FinanceView() } else { ExpensesView() }
            }
            .navigationTitle("Finance")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.nfBg.ignoresSafeArea())
        }
    }
}

// MARK: - More Tab
struct MoreTabView: View {
    @EnvironmentObject var store: DataStore

    var body: some View {
        NavigationView {
            List {
                Section {
                    NavigationLink(destination: TasksView()) {
                        Label("Tasks", systemImage: "checkmark.circle.fill")
                            .foregroundColor(Color.nfText)
                    }
                    NavigationLink(destination: AlertsView()) {
                        HStack {
                            Label("Alerts", systemImage: "exclamationmark.triangle.fill")
                                .foregroundColor(Color.nfText)
                            Spacer()
                            let active = store.activeAlerts().count
                            if active > 0 {
                                Text("\(active)")
                                    .font(.nfSmall())
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Color.nfDanger)
                                    .cornerRadius(10)
                            }
                        }
                    }
                    NavigationLink(destination: CalendarView()) {
                        Label("Calendar", systemImage: "calendar")
                            .foregroundColor(Color.nfText)
                    }
                } header: { Text("Operations").font(.nfCaption()) }

                Section {
                    NavigationLink(destination: ReportsView()) {
                        Label("Reports", systemImage: "chart.xyaxis.line")
                            .foregroundColor(Color.nfText)
                    }
                    NavigationLink(destination: NotesView()) {
                        Label("Notes & Photos", systemImage: "note.text")
                            .foregroundColor(Color.nfText)
                    }
                    NavigationLink(destination: HistoryView()) {
                        Label("History", systemImage: "clock.arrow.circlepath")
                            .foregroundColor(Color.nfText)
                    }
                } header: { Text("Records").font(.nfCaption()) }

                Section {
                    NavigationLink(destination: SettingsView()) {
                        Label("Settings", systemImage: "gearshape.fill")
                            .foregroundColor(Color.nfText)
                    }
                } header: { Text("App").font(.nfCaption()) }
            }
            .listStyle(.insetGrouped)
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
