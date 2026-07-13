import SwiftUI

struct FinanceView: View {
    @EnvironmentObject var store: DataStore

    var revenue: Double { store.totalRevenue() }
    var expenses: Double { store.totalExpenses() }
    var profit: Double { store.profit() }

    var monthRev: Double { store.monthRevenue() }
    var monthExp: Double { store.monthExpenses() }
    var monthProfit: Double { monthRev - monthExp }

    var expenseByCategory: [(String, Double, Color)] {
        ExpenseCategory.allCases.compactMap { cat in
            let total = store.expenses.filter { $0.category == cat }.reduce(0) { $0 + $1.amount }
            guard total > 0 else { return nil }
            return (cat.rawValue, total, Color.nfOrange)
        }
    }

    var last7DaysRevenue: [(String, Double)] {
        let cal = Calendar.current
        let fmt = DateFormatter(); fmt.dateFormat = "EEE"
        return (0..<7).map { i in
            let d = cal.date(byAdding: .day, value: -(6 - i), to: Date())!
            let rev = store.sales.filter { cal.isDate($0.date, inSameDayAs: d) }.reduce(0) { $0 + $1.total }
            return (fmt.string(from: d), rev)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Profit banner
                VStack(spacing: 12) {
                    Text("Overall Balance")
                        .font(.nfCaption())
                        .foregroundColor(Color.nfTextDim)
                    Text("$\(String(format: "%.2f", profit))")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundColor(profit >= 0 ? Color.nfGreenAct : Color.nfDanger)
                    HStack(spacing: 24) {
                        VStack(spacing: 2) {
                            Text("Revenue").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            Text("$\(String(format: "%.0f", revenue))").font(.nfCaption()).foregroundColor(Color.nfGreen)
                        }
                        VStack(spacing: 2) {
                            Text("Expenses").font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            Text("$\(String(format: "%.0f", expenses))").font(.nfCaption()).foregroundColor(Color.nfDanger)
                        }
                    }
                }
                .padding(20)
                .background(
                    LinearGradient(colors: [Color.nfBgSoft, Color.nfBg],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .cornerRadius(20)
                .padding(.horizontal, 20)
                .nfYellowGlow()

                // This month
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    NFMetricCard(title: "Month Rev.", value: "$\(String(format: "%.0f", monthRev))", icon: "arrow.up.circle.fill", accent: Color.nfGreen)
                    NFMetricCard(title: "Month Exp.", value: "$\(String(format: "%.0f", monthExp))", icon: "arrow.down.circle.fill", accent: Color.nfDanger)
                    NFMetricCard(title: "Month P/L", value: "$\(String(format: "%.0f", monthProfit))",
                                 icon: "chart.line.uptrend.xyaxis", accent: monthProfit >= 0 ? Color.nfGreen : Color.nfDanger)
                }
                .padding(.horizontal, 20)

                // Revenue chart
                VStack(alignment: .leading, spacing: 12) {
                    NFSectionHeader(title: "7-Day Revenue")
                    let maxRev = last7DaysRevenue.map(\.1).max() ?? 1
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(last7DaysRevenue, id: \.0) { day in
                            VStack(spacing: 4) {
                                if day.1 > 0 {
                                    Text("$\(String(format: "%.0f", day.1))")
                                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                                }
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.nfGreen)
                                    .frame(height: max(4, CGFloat(day.1 / max(maxRev, 1)) * 80))
                                Text(day.0).font(.nfSmall()).foregroundColor(Color.nfTextDim)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 110)
                    .padding(14)
                    .nfCard()
                }
                .padding(.horizontal, 20)

                // Expense breakdown
                if !expenseByCategory.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        NFSectionHeader(title: "Expense Breakdown")
                        ForEach(expenseByCategory, id: \.0) { item in
                            let pct = expenses > 0 ? item.1 / expenses : 0
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(item.0).font(.nfBody()).foregroundColor(Color.nfText)
                                    Spacer()
                                    Text("$\(String(format: "%.0f", item.1))")
                                        .font(.nfCaption()).foregroundColor(Color.nfTextSec)
                                    Text("(\(String(format: "%.0f", pct * 100))%)")
                                        .font(.nfSmall()).foregroundColor(Color.nfTextDim)
                                }
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 4).fill(Color.nfDivider).frame(height: 6)
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.nfOrange)
                                            .frame(width: geo.size.width * CGFloat(pct), height: 6)
                                    }
                                }
                                .frame(height: 6)
                            }
                            .padding(12).nfCard()
                        }
                    }
                    .padding(.horizontal, 20)
                }

                // Recent transactions
                VStack(alignment: .leading, spacing: 12) {
                    NFSectionHeader(title: "Recent Transactions")
                    let allTx = recentTransactions()
                    if allTx.isEmpty {
                        Text("No transactions yet").font(.nfBody()).foregroundColor(Color.nfTextDim).padding(.vertical, 8)
                    } else {
                        ForEach(allTx.prefix(8), id: \.id) { tx in
                            TransactionRow(tx: tx)
                        }
                    }
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 20)
            }
            .padding(.top, 12)
        }
        .background(Color.nfBg.ignoresSafeArea())
    }

    private func recentTransactions() -> [FinanceTx] {
        var txs: [FinanceTx] = []
        for s in store.sales {
            txs.append(FinanceTx(id: s.id, date: s.date, label: "Sale", amount: s.total, isIncome: true))
        }
        for e in store.expenses {
            txs.append(FinanceTx(id: e.id, date: e.date, label: e.category.emoji + " " + e.category.rawValue, amount: e.amount, isIncome: false))
        }
        return txs.sorted { $0.date > $1.date }
    }
}

struct FinanceTx: Identifiable {
    let id: UUID
    let date: Date
    let label: String
    let amount: Double
    let isIncome: Bool
}

struct TransactionRow: View {
    let tx: FinanceTx

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(tx.isIncome ? Color.nfGreen.opacity(0.2) : Color.nfDanger.opacity(0.2)).frame(width: 40, height: 40)
                Image(systemName: tx.isIncome ? "arrow.up" : "arrow.down")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(tx.isIncome ? Color.nfGreenAct : Color.nfDanger)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(tx.label).font(.nfBody()).foregroundColor(Color.nfText)
                Text(tx.date.formatted(date: .abbreviated, time: .omitted)).font(.nfSmall()).foregroundColor(Color.nfTextDim)
            }
            Spacer()
            Text((tx.isIncome ? "+" : "-") + "$\(String(format: "%.2f", tx.amount))")
                .font(.nfHeadline())
                .foregroundColor(tx.isIncome ? Color.nfGreenAct : Color.nfDanger)
        }
        .padding(10)
        .nfCard()
    }
}
