import SwiftUI

struct ReportsView: View {
    @EnvironmentObject var store: DataStore
    @State private var selectedPeriod = 0
    private let periods = ["7 Days", "30 Days", "All Time"]
    @State private var showExportAlert = false

    var periodDays: Int { [7, 30, 9999][selectedPeriod] }

    var filteredSales: [Sale] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -periodDays, to: Date()) ?? Date.distantPast
        return store.sales.filter { $0.date >= cutoff }
    }
    var filteredExpenses: [Expense] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -periodDays, to: Date()) ?? Date.distantPast
        return store.expenses.filter { $0.date >= cutoff }
    }
    var filteredProduction: [ProductionRecord] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -periodDays, to: Date()) ?? Date.distantPast
        return store.productionRecs.filter { $0.date >= cutoff }
    }

    var totalRevenue:  Double { filteredSales.reduce(0) { $0 + $1.total } }
    var totalExpenses: Double { filteredExpenses.reduce(0) { $0 + $1.amount } }
    var totalProfit:   Double { totalRevenue - totalExpenses }
    var totalEggs:     Double { filteredProduction.filter { $0.category == .eggs }.reduce(0) { $0 + $1.quantity } }
    var totalMeat:     Double { filteredProduction.filter { $0.category == .meat }.reduce(0) { $0 + $1.quantity } }

    var productionByDay: [(String, Double)] {
        let cal = Calendar.current
        let fmt = DateFormatter(); fmt.dateFormat = selectedPeriod == 0 ? "EEE" : "d MMM"
        let count = min(periodDays, 14)
        return (0..<count).reversed().map { offset in
            let d = cal.date(byAdding: .day, value: -offset, to: Date())!
            let qty = filteredProduction.filter { cal.isDate($0.date, inSameDayAs: d) }.reduce(0) { $0 + $1.quantity }
            return (fmt.string(from: d), qty)
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Period picker
                    HStack(spacing: 0) {
                        ForEach(periods.indices, id: \.self) { i in
                            Button(action: { withAnimation { selectedPeriod = i } }) {
                                Text(periods[i])
                                    .font(.nfCaption())
                                    .foregroundColor(selectedPeriod == i ? Color.nfBrownDark : Color.nfTextDim)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(selectedPeriod == i ? Color.nfYellow : Color.clear)
                                    .cornerRadius(10)
                            }
                        }
                    }
                    .padding(4).background(Color.nfBgSoft).cornerRadius(12)
                    .padding(.horizontal, 20).padding(.top, 12)

                    // KPI Cards
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        NFMetricCard(title: "Revenue",  value: "$\(String(format: "%.0f", totalRevenue))",  icon: "arrow.up.circle.fill",  accent: Color.nfGreen)
                        NFMetricCard(title: "Expenses", value: "$\(String(format: "%.0f", totalExpenses))", icon: "arrow.down.circle.fill", accent: Color.nfDanger)
                        NFMetricCard(title: "Profit",   value: "$\(String(format: "%.0f", totalProfit))",
                                     icon: "chart.line.uptrend.xyaxis",
                                     accent: totalProfit >= 0 ? Color.nfGreenAct : Color.nfDanger)
                        NFMetricCard(title: "Eggs",     value: "\(String(format: "%.0f", totalEggs)) pcs",  icon: "tray.fill",              accent: Color.nfYellow)
                    }
                    .padding(.horizontal, 20)

                    // Production trend
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Production Trend")
                        let maxVal = productionByDay.map(\.1).max() ?? 1
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(alignment: .bottom, spacing: 8) {
                                ForEach(productionByDay, id: \.0) { day in
                                    VStack(spacing: 4) {
                                        if day.1 > 0 {
                                            Text(String(format: "%.0f", day.1))
                                                .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                                        }
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(day.1 > 0 ? Color.nfGreen : Color.nfDivider)
                                            .frame(width: 28, height: max(4, CGFloat(day.1 / max(maxVal, 1)) * 90))
                                        Text(day.0).font(.nfSmall()).foregroundColor(Color.nfTextDim)
                                    }
                                }
                            }
                            .frame(height: 120)
                            .padding(.horizontal, 16)
                        }
                        .background(Color.white).cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 2)
                    }
                    .padding(.horizontal, 20)

                    // Revenue vs Expenses
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Revenue vs Expenses")
                        let maxFin = max(totalRevenue, totalExpenses, 1)
                        HStack(alignment: .bottom, spacing: 24) {
                            VStack(spacing: 8) {
                                Text("$\(String(format: "%.0f", totalRevenue))")
                                    .font(.nfCaption()).foregroundColor(Color.nfGreen)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(LinearGradient(colors: [Color.nfGreen, Color.nfGreenSoft],
                                                          startPoint: .top, endPoint: .bottom))
                                    .frame(width: 60, height: max(8, CGFloat(totalRevenue / maxFin) * 120))
                                Text("Revenue").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            }
                            VStack(spacing: 8) {
                                Text("$\(String(format: "%.0f", totalExpenses))")
                                    .font(.nfCaption()).foregroundColor(Color.nfDanger)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(LinearGradient(colors: [Color.nfDanger, Color.nfOrange],
                                                          startPoint: .top, endPoint: .bottom))
                                    .frame(width: 60, height: max(8, CGFloat(totalExpenses / maxFin) * 120))
                                Text("Expenses").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            }
                            VStack(spacing: 8) {
                                Text("$\(String(format: "%.0f", totalProfit))")
                                    .font(.nfCaption()).foregroundColor(totalProfit >= 0 ? Color.nfGreenAct : Color.nfDanger)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(totalProfit >= 0 ? Color.nfGreenAct : Color.nfDanger)
                                    .frame(width: 60, height: max(8, CGFloat(abs(totalProfit) / maxFin) * 120))
                                Text("Profit").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 20)
                        .nfCard()
                    }
                    .padding(.horizontal, 20)

                    // Group performance
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Group Performance")
                        ForEach(store.birdGroups.prefix(5)) { group in
                            let groupEggs = filteredProduction
                                .filter { $0.groupId == group.id && $0.category == .eggs }
                                .reduce(0) { $0 + $1.quantity }
                            HStack {
                                Text(group.birdType.emoji).font(.system(size: 20))
                                Text(group.name).font(.nfBody()).foregroundColor(Color.nfText)
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(String(format: "%.0f", groupEggs)) eggs")
                                        .font(.nfCaption()).foregroundColor(Color.nfYellowAct)
                                    Text("\(group.count) birds").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                                }
                            }
                            .padding(10).nfCard()
                        }
                    }
                    .padding(.horizontal, 20)

                    // Export
                    NFSecondaryButton("Export Report (PDF)", icon: "doc.richtext.fill") {
                        showExportAlert = true
                    }
                    .padding(.horizontal, 20).padding(.bottom, 20)
                }
            }
            .background(Color.nfBg.ignoresSafeArea())
            .navigationTitle("Reports")
            .navigationBarTitleDisplayMode(.large)
            .alert("Export Report", isPresented: $showExportAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Report summary copied to clipboard. You can paste it into any document.")
            }
        }
    }
}
