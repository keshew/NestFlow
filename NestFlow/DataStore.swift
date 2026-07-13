import Foundation
import Combine

final class DataStore: ObservableObject {
    static let shared = DataStore()

    @Published var birdGroups      : [BirdGroup]        = []
    @Published var coops           : [Coop]             = []
    @Published var productionRecs  : [ProductionRecord] = []
    @Published var sortedBatches   : [SortedBatch]      = []
    @Published var storageItems    : [StorageItem]      = []
    @Published var customers       : [Customer]         = []
    @Published var orders          : [Order]            = []
    @Published var sales           : [Sale]             = []
    @Published var expenses        : [Expense]          = []
    @Published var tasks           : [FarmTask]         = []
    @Published var alerts          : [FarmAlert]        = []
    @Published var calendarEvents  : [CalendarEvent]    = []
    @Published var notes           : [FarmNote]         = []
    @Published var history         : [HistoryEntry]     = []

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        loadAll()
        if birdGroups.isEmpty { seedSampleData() }
        generateAlerts()
    }

    // MARK: - Persistence
    private func docsURL() -> URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }

    private func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? encoder.encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func loadAll() {
        birdGroups     = load([BirdGroup].self,        key: "nf_birdGroups")     ?? []
        coops          = load([Coop].self,             key: "nf_coops")          ?? []
        productionRecs = load([ProductionRecord].self, key: "nf_productionRecs") ?? []
        sortedBatches  = load([SortedBatch].self,      key: "nf_sortedBatches")  ?? []
        storageItems   = load([StorageItem].self,      key: "nf_storageItems")   ?? []
        customers      = load([Customer].self,         key: "nf_customers")      ?? []
        orders         = load([Order].self,            key: "nf_orders")         ?? []
        sales          = load([Sale].self,             key: "nf_sales")          ?? []
        expenses       = load([Expense].self,          key: "nf_expenses")       ?? []
        tasks          = load([FarmTask].self,         key: "nf_tasks")          ?? []
        alerts         = load([FarmAlert].self,        key: "nf_alerts")         ?? []
        calendarEvents = load([CalendarEvent].self,    key: "nf_calendarEvents") ?? []
        notes          = load([FarmNote].self,         key: "nf_notes")          ?? []
        history        = load([HistoryEntry].self,     key: "nf_history")        ?? []
    }

    func persist() {
        save(birdGroups,     key: "nf_birdGroups")
        save(coops,          key: "nf_coops")
        save(productionRecs, key: "nf_productionRecs")
        save(sortedBatches,  key: "nf_sortedBatches")
        save(storageItems,   key: "nf_storageItems")
        save(customers,      key: "nf_customers")
        save(orders,         key: "nf_orders")
        save(sales,          key: "nf_sales")
        save(expenses,       key: "nf_expenses")
        save(tasks,          key: "nf_tasks")
        save(alerts,         key: "nf_alerts")
        save(calendarEvents, key: "nf_calendarEvents")
        save(notes,          key: "nf_notes")
        save(history,        key: "nf_history")
    }

    // MARK: - History
    private func record(_ action: HistoryAction, type: String, name: String, details: String = "") {
        let entry = HistoryEntry(action: action, entityType: type, entityName: name, details: details)
        history.insert(entry, at: 0)
        if history.count > 500 { history = Array(history.prefix(500)) }
        save(history, key: "nf_history")
    }

    // MARK: - Bird Groups
    func addGroup(_ g: BirdGroup) {
        birdGroups.insert(g, at: 0)
        save(birdGroups, key: "nf_birdGroups")
        record(.created, type: "Bird Group", name: g.name)
    }
    func updateGroup(_ g: BirdGroup) {
        if let idx = birdGroups.firstIndex(where: { $0.id == g.id }) {
            var updated = g; updated.updatedAt = Date()
            birdGroups[idx] = updated
            save(birdGroups, key: "nf_birdGroups")
            record(.updated, type: "Bird Group", name: g.name)
        }
    }
    func deleteGroup(_ g: BirdGroup) {
        birdGroups.removeAll { $0.id == g.id }
        save(birdGroups, key: "nf_birdGroups")
        record(.deleted, type: "Bird Group", name: g.name)
    }

    // MARK: - Coops
    func addCoop(_ c: Coop) {
        coops.insert(c, at: 0)
        save(coops, key: "nf_coops")
        record(.created, type: "Coop", name: c.name)
    }
    func updateCoop(_ c: Coop) {
        if let idx = coops.firstIndex(where: { $0.id == c.id }) {
            coops[idx] = c
            save(coops, key: "nf_coops")
            record(.updated, type: "Coop", name: c.name)
        }
    }
    func deleteCoop(_ c: Coop) {
        coops.removeAll { $0.id == c.id }
        save(coops, key: "nf_coops")
        record(.deleted, type: "Coop", name: c.name)
    }
    func occupancy(of coop: Coop) -> Int {
        birdGroups.filter { $0.coopId == coop.id }.reduce(0) { $0 + $1.count }
    }

    // MARK: - Production
    func addRecord(_ r: ProductionRecord) {
        productionRecs.insert(r, at: 0)
        let item = StorageItem(category: r.category, quantity: r.quantity,
                               dateAdded: r.date, expiryDate: expiryFor(r))
        storageItems.insert(item, at: 0)
        save(productionRecs, key: "nf_productionRecs")
        save(storageItems,   key: "nf_storageItems")
        record(.created, type: "Production Record", name: "\(r.category.rawValue) - \(r.quantity) \(r.category.unit)")
    }
    private func expiryFor(_ r: ProductionRecord) -> Date? {
        switch r.category {
        case .eggs:  return Calendar.current.date(byAdding: .day, value: 21, to: r.date)
        case .meat:  return Calendar.current.date(byAdding: .day, value: 5,  to: r.date)
        case .other: return nil
        }
    }
    func deleteRecord(_ r: ProductionRecord) {
        productionRecs.removeAll { $0.id == r.id }
        save(productionRecs, key: "nf_productionRecs")
        record(.deleted, type: "Production Record", name: r.category.rawValue)
    }
    func todayProduction() -> Double {
        let cal = Calendar.current
        return productionRecs
            .filter { cal.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.quantity }
    }
    func weekProduction() -> [Double] {
        let cal = Calendar.current
        return (0..<7).map { offset in
            let d = cal.date(byAdding: .day, value: -offset, to: Date())!
            return productionRecs
                .filter { cal.isDate($0.date, inSameDayAs: d) }
                .reduce(0) { $0 + $1.quantity }
        }.reversed()
    }

    // MARK: - Sorting
    func addSortedBatch(_ b: SortedBatch) {
        sortedBatches.insert(b, at: 0)
        save(sortedBatches, key: "nf_sortedBatches")
        record(.created, type: "Sorted Batch", name: "Batch \(b.total) eggs")
    }
    func deleteSortedBatch(_ b: SortedBatch) {
        sortedBatches.removeAll { $0.id == b.id }
        save(sortedBatches, key: "nf_sortedBatches")
        record(.deleted, type: "Sorted Batch", name: "Batch")
    }

    // MARK: - Storage
    func addStorageItem(_ item: StorageItem) {
        storageItems.insert(item, at: 0)
        save(storageItems, key: "nf_storageItems")
        record(.created, type: "Storage Item", name: item.category.rawValue)
    }
    func updateStorageItem(_ item: StorageItem) {
        if let idx = storageItems.firstIndex(where: { $0.id == item.id }) {
            storageItems[idx] = item
            save(storageItems, key: "nf_storageItems")
            record(.updated, type: "Storage Item", name: item.category.rawValue)
        }
    }
    func deleteStorageItem(_ item: StorageItem) {
        storageItems.removeAll { $0.id == item.id }
        save(storageItems, key: "nf_storageItems")
        record(.deleted, type: "Storage Item", name: item.category.rawValue)
    }
    func totalStorage(for category: ProductionCategory) -> Double {
        storageItems.filter { $0.category == category && !$0.isExpired }.reduce(0) { $0 + $1.quantity }
    }

    // MARK: - Customers
    func addCustomer(_ c: Customer) {
        customers.insert(c, at: 0)
        save(customers, key: "nf_customers")
        record(.created, type: "Customer", name: c.name)
    }
    func updateCustomer(_ c: Customer) {
        if let idx = customers.firstIndex(where: { $0.id == c.id }) {
            customers[idx] = c
            save(customers, key: "nf_customers")
            record(.updated, type: "Customer", name: c.name)
        }
    }
    func deleteCustomer(_ c: Customer) {
        customers.removeAll { $0.id == c.id }
        save(customers, key: "nf_customers")
        record(.deleted, type: "Customer", name: c.name)
    }
    func customer(id: UUID) -> Customer? { customers.first { $0.id == id } }

    // MARK: - Orders
    func addOrder(_ o: Order) {
        orders.insert(o, at: 0)
        save(orders, key: "nf_orders")
        record(.created, type: "Order", name: "Order #\(String(o.id.uuidString.prefix(6)))")
    }
    func updateOrder(_ o: Order) {
        if let idx = orders.firstIndex(where: { $0.id == o.id }) {
            var updated = o; updated.updatedAt = Date()
            orders[idx] = updated
            save(orders, key: "nf_orders")
            record(.updated, type: "Order", name: "Order #\(String(o.id.uuidString.prefix(6)))")
        }
    }
    func deleteOrder(_ o: Order) {
        orders.removeAll { $0.id == o.id }
        save(orders, key: "nf_orders")
        record(.deleted, type: "Order", name: "Order")
    }
    func pendingOrdersCount() -> Int { orders.filter { $0.status == .pending || $0.status == .confirmed }.count }

    // MARK: - Sales
    func addSale(_ s: Sale) {
        sales.insert(s, at: 0)
        save(sales, key: "nf_sales")
        record(.created, type: "Sale", name: "Sale $\(String(format: "%.2f", s.total))")
    }
    func deleteSale(_ s: Sale) {
        sales.removeAll { $0.id == s.id }
        save(sales, key: "nf_sales")
        record(.deleted, type: "Sale", name: "Sale")
    }
    func totalRevenue() -> Double { sales.reduce(0) { $0 + $1.total } }
    func todayRevenue() -> Double {
        let cal = Calendar.current
        return sales.filter { cal.isDateInToday($0.date) }.reduce(0) { $0 + $1.total }
    }
    func monthRevenue() -> Double {
        let cal = Calendar.current
        let now = Date()
        return sales.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }.reduce(0) { $0 + $1.total }
    }

    // MARK: - Expenses
    func addExpense(_ e: Expense) {
        expenses.insert(e, at: 0)
        save(expenses, key: "nf_expenses")
        record(.created, type: "Expense", name: e.category.rawValue)
    }
    func updateExpense(_ e: Expense) {
        if let idx = expenses.firstIndex(where: { $0.id == e.id }) {
            expenses[idx] = e
            save(expenses, key: "nf_expenses")
            record(.updated, type: "Expense", name: e.category.rawValue)
        }
    }
    func deleteExpense(_ e: Expense) {
        expenses.removeAll { $0.id == e.id }
        save(expenses, key: "nf_expenses")
        record(.deleted, type: "Expense", name: e.category.rawValue)
    }
    func totalExpenses() -> Double { expenses.reduce(0) { $0 + $1.amount } }
    func monthExpenses() -> Double {
        let cal = Calendar.current; let now = Date()
        return expenses.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }.reduce(0) { $0 + $1.amount }
    }
    func profit() -> Double { totalRevenue() - totalExpenses() }

    // MARK: - Tasks
    func addTask(_ t: FarmTask) {
        tasks.insert(t, at: 0)
        save(tasks, key: "nf_tasks")
        record(.created, type: "Task", name: t.title)
    }
    func completeTask(_ t: FarmTask) {
        if let idx = tasks.firstIndex(where: { $0.id == t.id }) {
            tasks[idx].isCompleted = true
            tasks[idx].completedAt = Date()
            save(tasks, key: "nf_tasks")
            record(.completed, type: "Task", name: t.title)
        }
    }
    func uncompleteTask(_ t: FarmTask) {
        if let idx = tasks.firstIndex(where: { $0.id == t.id }) {
            tasks[idx].isCompleted = false
            tasks[idx].completedAt = nil
            save(tasks, key: "nf_tasks")
        }
    }
    func updateTask(_ t: FarmTask) {
        if let idx = tasks.firstIndex(where: { $0.id == t.id }) {
            tasks[idx] = t
            save(tasks, key: "nf_tasks")
            record(.updated, type: "Task", name: t.title)
        }
    }
    func deleteTask(_ t: FarmTask) {
        tasks.removeAll { $0.id == t.id }
        save(tasks, key: "nf_tasks")
        record(.deleted, type: "Task", name: t.title)
    }
    func todayTasks() -> [FarmTask] {
        let cal = Calendar.current
        return tasks.filter { cal.isDateInToday($0.dueDate) }.sorted { !$0.isCompleted && $1.isCompleted }
    }

    // MARK: - Alerts
    func addAlert(_ a: FarmAlert) {
        alerts.insert(a, at: 0)
        save(alerts, key: "nf_alerts")
    }
    func resolveAlert(_ a: FarmAlert) {
        if let idx = alerts.firstIndex(where: { $0.id == a.id }) {
            alerts[idx].isResolved = true
            save(alerts, key: "nf_alerts")
        }
    }
    func snoozeAlert(_ a: FarmAlert, hours: Int = 24) {
        if let idx = alerts.firstIndex(where: { $0.id == a.id }) {
            alerts[idx].snoozedUntil = Date().addingTimeInterval(Double(hours) * 3600)
            save(alerts, key: "nf_alerts")
        }
    }
    func activeAlerts() -> [FarmAlert] { alerts.filter { $0.isActive } }
    func generateAlerts() {
        var newAlerts: [FarmAlert] = []
        let existingTitles = Set(alerts.filter { !$0.isResolved }.map { $0.title })
        for group in birdGroups where group.status == .sick {
            let title = "\(group.name) needs treatment"
            if !existingTitles.contains(title) {
                newAlerts.append(FarmAlert(type: .risk, title: title,
                    message: "Bird group \(group.name) is marked as sick.", date: Date()))
            }
        }
        for item in storageItems where item.isExpiringSoon {
            let title = "\(item.category.rawValue) expiring soon"
            if !existingTitles.contains(title) {
                newAlerts.append(FarmAlert(type: .expiringSoon, title: title,
                    message: "Storage item expiring in less than 3 days.", date: Date()))
            }
        }
        let overdueTasks = tasks.filter { !$0.isCompleted && $0.dueDate < Date() }
        for task in overdueTasks {
            let title = "Overdue: \(task.title)"
            if !existingTitles.contains(title) {
                newAlerts.append(FarmAlert(type: .missed, title: title,
                    message: "Task was due on \(task.dueDate.formatted(date: .abbreviated, time: .omitted)).",
                    date: Date()))
            }
        }
        if !newAlerts.isEmpty {
            alerts = newAlerts + alerts
            save(alerts, key: "nf_alerts")
        }
    }

    // MARK: - Calendar
    func addEvent(_ e: CalendarEvent) {
        calendarEvents.insert(e, at: 0)
        save(calendarEvents, key: "nf_calendarEvents")
        record(.created, type: "Event", name: e.title)
    }
    func updateEvent(_ e: CalendarEvent) {
        if let idx = calendarEvents.firstIndex(where: { $0.id == e.id }) {
            calendarEvents[idx] = e
            save(calendarEvents, key: "nf_calendarEvents")
        }
    }
    func deleteEvent(_ e: CalendarEvent) {
        calendarEvents.removeAll { $0.id == e.id }
        save(calendarEvents, key: "nf_calendarEvents")
    }
    func events(for date: Date) -> [CalendarEvent] {
        let cal = Calendar.current
        return calendarEvents.filter { cal.isDate($0.date, inSameDayAs: date) }
    }

    // MARK: - Notes
    func addNote(_ n: FarmNote) {
        notes.insert(n, at: 0)
        save(notes, key: "nf_notes")
        record(.created, type: "Note", name: n.title)
    }
    func updateNote(_ n: FarmNote) {
        if let idx = notes.firstIndex(where: { $0.id == n.id }) {
            notes[idx] = n
            save(notes, key: "nf_notes")
        }
    }
    func deleteNote(_ n: FarmNote) {
        notes.removeAll { $0.id == n.id }
        save(notes, key: "nf_notes")
        record(.deleted, type: "Note", name: n.title)
    }

    // MARK: - Sample Data
    private func seedSampleData() {
        let coop1 = Coop(name: "Coop A", capacity: 200, condition: .good, notes: "Main laying coop")
        let coop2 = Coop(name: "Coop B", capacity: 150, condition: .excellent, notes: "Broiler house")
        coops = [coop1, coop2]
        save(coops, key: "nf_coops")

        let g1 = BirdGroup(name: "Laying Hens", birdType: .chicken, count: 120, ageWeeks: 32,
                           coopId: coop1.id, notes: "Main laying flock", status: .healthy)
        let g2 = BirdGroup(name: "Broilers", birdType: .chicken, count: 80, ageWeeks: 6,
                           coopId: coop2.id, notes: "Ready for processing in 2 weeks", status: .monitoring)
        let g3 = BirdGroup(name: "Ducks", birdType: .duck, count: 30, ageWeeks: 18,
                           coopId: nil, notes: "Free-range ducks", status: .healthy)
        birdGroups = [g1, g2, g3]
        save(birdGroups, key: "nf_birdGroups")

        let cal = Calendar.current
        var recs: [ProductionRecord] = []
        for day in 0..<14 {
            let d = cal.date(byAdding: .day, value: -day, to: Date())!
            recs.append(ProductionRecord(groupId: g1.id, date: d, quantity: Double.random(in: 90...115), category: .eggs, notes: ""))
            if day < 3 {
                recs.append(ProductionRecord(groupId: g3.id, date: d, quantity: Double.random(in: 18...25), category: .eggs, notes: ""))
            }
        }
        productionRecs = recs
        save(productionRecs, key: "nf_productionRecs")

        let si1 = StorageItem(category: .eggs, quantity: 340, dateAdded: cal.date(byAdding: .day, value: -3, to: Date())!,
                              expiryDate: cal.date(byAdding: .day, value: 18, to: Date())!)
        let si2 = StorageItem(category: .eggs, quantity: 120, dateAdded: cal.date(byAdding: .day, value: -1, to: Date())!,
                              expiryDate: cal.date(byAdding: .day, value: 2, to: Date())!)
        storageItems = [si1, si2]
        save(storageItems, key: "nf_storageItems")

        let c1 = Customer(name: "Green Market Co.", phone: "+1 555-0101", email: "orders@greenmarket.com", address: "123 Farm Rd")
        let c2 = Customer(name: "Julia Cafe", phone: "+1 555-0202", email: "julia@cafe.com", address: "456 Main St")
        let c3 = Customer(name: "Bob's Grocery", phone: "+1 555-0303", email: "bob@grocery.com", address: "789 Oak Ave")
        customers = [c1, c2, c3]
        save(customers, key: "nf_customers")

        let o1 = Order(customerId: c1.id, date: cal.date(byAdding: .day, value: -2, to: Date())!,
                       deliveryDate: cal.date(byAdding: .day, value: 1, to: Date()),
                       status: .confirmed,
                       items: [OrderItem(category: .eggs, quantity: 100, pricePerUnit: 0.45)])
        let o2 = Order(customerId: c2.id, date: cal.date(byAdding: .day, value: -1, to: Date())!,
                       status: .pending,
                       items: [OrderItem(category: .eggs, quantity: 60, pricePerUnit: 0.50)])
        orders = [o1, o2]
        save(orders, key: "nf_orders")

        let s1 = Sale(orderId: nil, customerId: c3.id, date: cal.date(byAdding: .day, value: -5, to: Date())!,
                      items: [OrderItem(category: .eggs, quantity: 200, pricePerUnit: 0.42)])
        let s2 = Sale(orderId: nil, customerId: c1.id, date: cal.date(byAdding: .day, value: -10, to: Date())!,
                      items: [OrderItem(category: .eggs, quantity: 300, pricePerUnit: 0.42)])
        sales = [s1, s2]
        save(sales, key: "nf_sales")

        let e1 = Expense(category: .feed, amount: 450, date: cal.date(byAdding: .day, value: -7, to: Date())!, notes: "Monthly feed")
        let e2 = Expense(category: .medicine, amount: 80, date: cal.date(byAdding: .day, value: -3, to: Date())!, notes: "Vitamins")
        let e3 = Expense(category: .utilities, amount: 120, date: cal.date(byAdding: .day, value: -14, to: Date())!, notes: "Electricity")
        expenses = [e1, e2, e3]
        save(expenses, key: "nf_expenses")

        let t1 = FarmTask(title: "Clean coop A", category: .cleaning, priority: .high, dueDate: Date(), isCompleted: false)
        let t2 = FarmTask(title: "Check water levels", category: .feeding, priority: .medium, dueDate: Date(), isCompleted: true, completedAt: Date())
        let t3 = FarmTask(title: "Prepare feed bags", category: .feeding, priority: .medium, dueDate: cal.date(byAdding: .day, value: 1, to: Date())!, isCompleted: false)
        tasks = [t1, t2, t3]
        save(tasks, key: "nf_tasks")

        let ev1 = CalendarEvent(title: "Morning feeding", type: .feeding, date: Date(), notes: "All coops")
        let ev2 = CalendarEvent(title: "Health check - Broilers", type: .care, date: cal.date(byAdding: .day, value: 2, to: Date())!, notes: "Check weight and condition", groupId: g2.id)
        calendarEvents = [ev1, ev2]
        save(calendarEvents, key: "nf_calendarEvents")

        let n1 = FarmNote(title: "Feed supplier contacts", content: "AgriSupply: +1 555-9000\nFeedCo: +1 555-9001", groupId: nil, date: Date())
        notes = [n1]
        save(notes, key: "nf_notes")
    }
}
