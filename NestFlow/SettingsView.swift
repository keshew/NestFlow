import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var appVM: AppViewModel
    @EnvironmentObject var store: DataStore
    @State private var showClearAlert    = false
    @State private var showSavedToast    = false
    @State private var toastMessage      = ""
    @State private var showExportAlert   = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.nfBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Farm profile header
                        VStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [Color.nfYellow, Color.nfYellowAct],
                                                          startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .frame(width: 80, height: 80)
                                Image(systemName: "house.fill")
                                    .font(.system(size: 36))
                                    .foregroundColor(Color.nfBrownDark)
                            }
                            .nfYellowGlow()

                            Text("My Farm")
                                .font(.nfTitle2()).foregroundColor(Color.nfText)
                            Text("\(store.birdGroups.count) groups · \(store.birdGroups.reduce(0) { $0 + $1.count }) birds")
                                .font(.nfCaption()).foregroundColor(Color.nfTextDim)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color.nfBgSoft).cornerRadius(20)
                        .padding(.horizontal, 20).padding(.top, 12)

                        // Appearance
                        SettingsSection(title: "Appearance", icon: "paintbrush.fill") {
                            VStack(spacing: 0) {
                                SettingsRow(title: "Theme") {
                                    Picker("", selection: $appVM.themeRaw) {
                                        Text("System").tag("system")
                                        Text("Light").tag("light")
                                        Text("Dark").tag("dark")
                                    }
                                    .pickerStyle(.segmented)
                                    .frame(width: 180)
                                }
                                Divider().padding(.leading, 16).background(Color.nfDivider)
                                SettingsRow(title: "Temperature Unit") {
                                    Picker("", selection: $appVM.temperatureUnit) {
                                        Text("°C").tag("Celsius")
                                        Text("°F").tag("Fahrenheit")
                                    }
                                    .pickerStyle(.segmented)
                                    .frame(width: 100)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // Notifications
                        SettingsSection(title: "Notifications", icon: "bell.fill") {
                            VStack(spacing: 0) {
                                SettingsToggleRow(title: "Daily Care Reminder", icon: "sun.max.fill",
                                                  isOn: $appVM.notifDailyEnabled) {
                                    if appVM.notifDailyEnabled {
                                        appVM.requestNotificationPermission()
                                        appVM.scheduleNotifications()
                                    }
                                    showToast("Daily reminder " + (appVM.notifDailyEnabled ? "enabled" : "disabled"))
                                }
                                Divider().padding(.leading, 44).background(Color.nfDivider)
                                SettingsToggleRow(title: "Health Check Reminder", icon: "heart.fill",
                                                  isOn: $appVM.notifHealthEnabled) {
                                    appVM.scheduleNotifications()
                                    showToast("Health reminder " + (appVM.notifHealthEnabled ? "enabled" : "disabled"))
                                }
                                Divider().padding(.leading, 44).background(Color.nfDivider)
                                SettingsToggleRow(title: "Low Stock Alert", icon: "archivebox.fill",
                                                  isOn: $appVM.notifStockEnabled) {
                                    appVM.scheduleNotifications()
                                    showToast("Stock alert " + (appVM.notifStockEnabled ? "enabled" : "disabled"))
                                }
                                Divider().padding(.leading, 44).background(Color.nfDivider)
                                SettingsRow(title: "Reminder Hour") {
                                    Stepper("\(appVM.notifHour):00",
                                            value: $appVM.notifHour,
                                            in: 5...20) { _ in
                                        appVM.scheduleNotifications()
                                        showToast("Hour set to \(appVM.notifHour):00")
                                    }
                                    .font(.nfBody())
                                    .foregroundColor(Color.nfText)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // Data
                        SettingsSection(title: "Data & Backup", icon: "externaldrive.fill") {
                            VStack(spacing: 0) {
                                SettingsActionRow(title: "Export Data", icon: "square.and.arrow.up") {
                                    showExportAlert = true
                                }
                                Divider().padding(.leading, 44).background(Color.nfDivider)
                                SettingsActionRow(title: "Clear All Data", icon: "trash.fill", isDestructive: true) {
                                    showClearAlert = true
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // About
                        SettingsSection(title: "About", icon: "info.circle.fill") {
                            VStack(spacing: 0) {
                                SettingsInfoRow(title: "Version", value: "1.0.0")
                                Divider().padding(.leading, 16).background(Color.nfDivider)
                                SettingsInfoRow(title: "Bird Groups", value: "\(store.birdGroups.count)")
                                Divider().padding(.leading, 16).background(Color.nfDivider)
                                SettingsInfoRow(title: "Total Records", value: "\(store.productionRecs.count)")
                                Divider().padding(.leading, 16).background(Color.nfDivider)
                                SettingsInfoRow(title: "Total Sales", value: "\(store.sales.count)")
                            }
                        }
                        .padding(.horizontal, 20)

                        Text("NestFlow · Poultry Farm Manager")
                            .font(.nfSmall())
                            .foregroundColor(Color.nfTextDim)
                            .padding(.bottom, 20)
                    }
                }

                // Toast overlay
                if showSavedToast {
                    VStack {
                        Spacer()
                        Text(toastMessage)
                            .font(.nfCaption())
                            .foregroundColor(.white)
                            .padding(.horizontal, 20).padding(.vertical, 10)
                            .background(Color.nfGreenAct.cornerRadius(20))
                            .padding(.bottom, 24)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .ignoresSafeArea()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Clear All Data", isPresented: $showClearAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) { clearAllData() }
            } message: {
                Text("This will permanently delete all your farm data. This cannot be undone.")
            }
            .alert("Export Data", isPresented: $showExportAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your data has been exported to a summary. In a production build this would generate a CSV or PDF file.")
            }
        }
    }

    private func showToast(_ msg: String) {
        toastMessage = msg
        withAnimation(.spring()) { showSavedToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showSavedToast = false }
        }
    }

    private func clearAllData() {
        store.birdGroups = []; store.coops = []; store.productionRecs = []
        store.sortedBatches = []; store.storageItems = []; store.customers = []
        store.orders = []; store.sales = []; store.expenses = []; store.tasks = []
        store.alerts = []; store.calendarEvents = []; store.notes = []; store.history = []
        store.persist()
        showToast("All data cleared")
    }
}

// MARK: - Settings Components
struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 13)).foregroundColor(Color.nfBrownLight)
                Text(title.uppercased()).font(.nfSmall()).foregroundColor(Color.nfTextDim)
            }
            .padding(.horizontal, 4)
            VStack(spacing: 0) { content }
                .background(Color.white).cornerRadius(16)
                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
        }
    }
}

struct SettingsRow<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack {
            Text(title).font(.nfBody()).foregroundColor(Color.nfText)
            Spacer()
            trailing
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct SettingsToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    var onChange: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 16)).foregroundColor(Color.nfBrownLight).frame(width: 28)
            Text(title).font(.nfBody()).foregroundColor(Color.nfText)
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(Color.nfYellow)
                .onChange(of: isOn) { _ in onChange?() }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}

struct SettingsActionRow: View {
    let title: String
    let icon: String
    var isDestructive: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(isDestructive ? Color.nfDanger : Color.nfBrownLight)
                    .frame(width: 28)
                Text(title)
                    .font(.nfBody())
                    .foregroundColor(isDestructive ? Color.nfDanger : Color.nfText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.nfTextDim)
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
    }
}

struct SettingsInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).font(.nfBody()).foregroundColor(Color.nfText)
            Spacer()
            Text(value).font(.nfBody()).foregroundColor(Color.nfTextDim)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
