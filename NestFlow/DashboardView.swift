import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: DataStore
    @EnvironmentObject var appVM: AppViewModel
    @State private var showAddRecord  = false
    @State private var showAddTask    = false
    @State private var confirmMessage = ""
    @State private var showConfirm    = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Date header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Date().formatted(.dateTime.weekday(.wide).month().day()))
                                .font(.nfCaption())
                                .foregroundColor(Color.nfTextDim)
                            Text("Good Morning!")
                                .font(.nfTitle())
                                .foregroundColor(Color.nfText)
                        }
                        Spacer()
                        ZStack {
                            Circle().fill(Color.nfYellow.opacity(0.2)).frame(width: 46, height: 46)
                            Image(systemName: "sun.max.fill")
                                .foregroundColor(Color.nfYellow)
                                .font(.system(size: 22))
                        }
                    }
                    .padding(.horizontal, 20)

                    // Main metrics grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        NFMetricCard(
                            title: "Today's Eggs",
                            value: String(format: "%.0f", store.todayProduction()),
                            icon: "tray.fill",
                            accent: Color.nfYellow,
                            subtitle: "pcs collected"
                        )
                        NFMetricCard(
                            title: "In Storage",
                            value: String(format: "%.0f", store.totalStorage(for: .eggs)),
                            icon: "archivebox.fill",
                            accent: Color.nfBrown,
                            subtitle: "eggs available"
                        )
                        NFMetricCard(
                            title: "Active Orders",
                            value: "\(store.pendingOrdersCount())",
                            icon: "bag.fill",
                            accent: Color.nfInfo,
                            subtitle: "pending"
                        )
                        NFMetricCard(
                            title: "Month Revenue",
                            value: "$\(String(format: "%.0f", store.monthRevenue()))",
                            icon: "dollarsign.circle.fill",
                            accent: Color.nfGreen,
                            subtitle: "+this month"
                        )
                    }
                    .padding(.horizontal, 20)

                    // Quick Actions
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Quick Actions")
                        HStack(spacing: 12) {
                            QuickActionButton(icon: "plus.circle.fill", label: "Add Record", color: Color.nfYellow) {
                                showAddRecord = true
                            }
                            QuickActionButton(icon: "checkmark.circle.fill", label: "Add Task", color: Color.nfGreen) {
                                showAddTask = true
                            }
                            QuickActionButton(icon: "exclamationmark.triangle.fill", label: "Alerts", color: Color.nfDanger) {
                                appVM.activeTab = 4
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Today's Tasks
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Today's Tasks", actionTitle: "All Tasks") {
                            appVM.activeTab = 4
                        }
                        let todayTasks = store.todayTasks()
                        if todayTasks.isEmpty {
                            Text("No tasks for today")
                                .font(.nfBody())
                                .foregroundColor(Color.nfTextDim)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(todayTasks.prefix(4)) { task in
                                DashTaskRow(task: task)
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Active Alerts
                    let activeAlerts = store.activeAlerts()
                    if !activeAlerts.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            NFSectionHeader(title: "Alerts", actionTitle: "See All") {
                                appVM.activeTab = 4
                            }
                            ForEach(activeAlerts.prefix(3)) { alert in
                                DashAlertRow(alert: alert)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    // Weekly Production Chart
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "7-Day Production")
                        let weekData = store.weekProduction()
                        let days = shortDays()
                        let maxVal = weekData.max() ?? 1
                        HStack(alignment: .bottom, spacing: 8) {
                            ForEach(0..<7, id: \.self) { i in
                                VStack(spacing: 4) {
                                    if weekData[i] > 0 {
                                        Text(String(format: "%.0f", weekData[i]))
                                            .font(.nfSmall())
                                            .foregroundColor(Color.nfTextDim)
                                    }
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(i == 6 ? Color.nfYellow : Color.nfGreenSoft)
                                        .frame(height: maxVal > 0 ? max(6, CGFloat(weekData[i] / maxVal) * 80) : 6)
                                    Text(days[i])
                                        .font(.nfSmall())
                                        .foregroundColor(Color.nfTextDim)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 110)
                        .padding(14)
                        .nfCard()
                    }
                    .padding(.horizontal, 20)

                    // Bird Groups summary
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Bird Groups", actionTitle: "Manage") {
                            appVM.activeTab = 1
                        }
                        if store.birdGroups.isEmpty {
                            NFEmptyState(icon: "pawprint.fill", title: "No Groups", subtitle: "Add your first bird group")
                        } else {
                            ForEach(store.birdGroups.prefix(3)) { group in
                                DashGroupRow(group: group, coop: group.coopId.flatMap { id in store.coops.first { $0.id == id } })
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 20)
                }
                .padding(.top, 12)
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button(action: {
                store.generateAlerts()
                showConfirm = true
                confirmMessage = "Alerts refreshed"
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { showConfirm = false }
            }) {
                Image(systemName: "arrow.clockwise.circle.fill")
                    .foregroundColor(Color.nfBrown)
                    .font(.system(size: 20))
            })
            .overlay(
                Group {
                    if showConfirm {
                        Text(confirmMessage)
                            .font(.nfCaption())
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.nfGreenAct.cornerRadius(20))
                            .padding(.bottom, 24)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .animation(.spring(), value: showConfirm)
                    }
                },
                alignment: .bottom
            )
        }
        .sheet(isPresented: $showAddRecord) { AddRecordView() }
        .sheet(isPresented: $showAddTask)   { AddTaskView() }
    }

    private func shortDays() -> [String] {
        let cal = Calendar.current
        let fmt = DateFormatter(); fmt.dateFormat = "EEE"
        return (0..<7).map { i in
            let d = cal.date(byAdding: .day, value: -(6 - i), to: Date())!
            return fmt.string(from: d)
        }
    }
}

// MARK: - Sub components
struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) { pressed = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring()) { pressed = false }
            }
            action()
        }) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(color.opacity(0.2)).frame(width: 46, height: 46)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(.nfSmall())
                    .foregroundColor(Color.nfTextSec)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .nfCard()
            .scaleEffect(pressed ? 0.94 : 1.0)
        }
    }
}

struct DashTaskRow: View {
    @EnvironmentObject var store: DataStore
    let task: FarmTask

    var body: some View {
        HStack(spacing: 12) {
            Button(action: {
                if task.isCompleted { store.uncompleteTask(task) }
                else { store.completeTask(task) }
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(task.isCompleted ? Color.nfGreen : Color.nfDividerStr)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.nfBody())
                    .foregroundColor(task.isCompleted ? Color.nfTextDim : Color.nfText)
                    .strikethrough(task.isCompleted)
                Text(task.category.emoji + " " + task.category.rawValue)
                    .font(.nfSmall())
                    .foregroundColor(Color.nfTextDim)
            }
            Spacer()
            NFStatusBadge(text: task.priority.rawValue, color: Color(hex: task.priority.colorHex))
        }
        .padding(12)
        .nfCard()
    }
}

struct DashAlertRow: View {
    let alert: FarmAlert

    var body: some View {
        HStack(spacing: 12) {
            Text(alert.type.emoji)
                .font(.system(size: 22))
            VStack(alignment: .leading, spacing: 2) {
                Text(alert.title)
                    .font(.nfBody())
                    .foregroundColor(Color.nfText)
                Text(alert.message)
                    .font(.nfSmall())
                    .foregroundColor(Color.nfTextDim)
                    .lineLimit(1)
            }
            Spacer()
            NFStatusBadge(text: alert.type.rawValue, color: Color(hex: alert.type.colorHex))
        }
        .padding(12)
        .nfCard()
    }
}

struct DashGroupRow: View {
    let group: BirdGroup
    let coop: Coop?

    var body: some View {
        HStack(spacing: 12) {
            Text(group.birdType.emoji)
                .font(.system(size: 28))
                .frame(width: 44, height: 44)
                .background(Color.nfYellow.opacity(0.2))
                .cornerRadius(12)
            VStack(alignment: .leading, spacing: 3) {
                Text(group.name)
                    .font(.nfHeadline())
                    .foregroundColor(Color.nfText)
                HStack(spacing: 8) {
                    Text("\(group.count) birds")
                        .font(.nfSmall())
                        .foregroundColor(Color.nfTextDim)
                    if let coop = coop {
                        Text("• " + coop.name)
                            .font(.nfSmall())
                            .foregroundColor(Color.nfTextDim)
                    }
                }
            }
            Spacer()
            NFStatusBadge(text: group.status.rawValue, color: Color(hex: group.status.colorHex))
        }
        .padding(12)
        .nfCard()
    }
}
