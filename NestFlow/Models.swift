import Foundation
import SwiftUI

// MARK: - Enums

enum BirdType: String, Codable, CaseIterable, Identifiable {
    case chicken = "Chicken"
    case turkey  = "Turkey"
    case duck    = "Duck"
    case goose   = "Goose"
    case quail   = "Quail"
    case other   = "Other"
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .chicken: return "🐔"; case .turkey: return "🦃"
        case .duck: return "🦆"; case .goose: return "🪿"
        case .quail: return "🐦"; case .other: return "🐓"
        }
    }
}

enum GroupStatus: String, Codable, CaseIterable, Identifiable {
    case healthy    = "Healthy"
    case monitoring = "Monitoring"
    case sick       = "Sick"
    case treatment  = "Treatment"
    var id: String { rawValue }
    var colorHex: String {
        switch self {
        case .healthy: return "22C55E"; case .monitoring: return "FACC15"
        case .sick: return "EF4444"; case .treatment: return "F97316"
        }
    }
}

enum ProductionCategory: String, Codable, CaseIterable, Identifiable {
    case eggs  = "Eggs"
    case meat  = "Meat"
    case other = "Other"
    var id: String { rawValue }
    var emoji: String {
        switch self { case .eggs: return "🥚"; case .meat: return "🍗"; case .other: return "📦" }
    }
    var unit: String {
        switch self { case .eggs: return "pcs"; case .meat: return "kg"; case .other: return "units" }
    }
}

enum EggGrade: String, Codable, CaseIterable, Identifiable {
    case premium = "Premium"
    case first   = "First"
    case second  = "Second"
    case cracked = "Cracked"
    var id: String { rawValue }
    var colorHex: String {
        switch self {
        case .premium: return "FACC15"; case .first: return "22C55E"
        case .second: return "F97316"; case .cracked: return "EF4444"
        }
    }
}

enum CoopCondition: String, Codable, CaseIterable, Identifiable {
    case excellent = "Excellent"
    case good      = "Good"
    case fair      = "Fair"
    case poor      = "Poor"
    var id: String { rawValue }
    var colorHex: String {
        switch self {
        case .excellent: return "22C55E"; case .good: return "4ADE80"
        case .fair: return "FACC15"; case .poor: return "EF4444"
        }
    }
}

enum OrderStatus: String, Codable, CaseIterable, Identifiable {
    case pending   = "Pending"
    case confirmed = "Confirmed"
    case packed    = "Packed"
    case delivered = "Delivered"
    case cancelled = "Cancelled"
    var id: String { rawValue }
    var colorHex: String {
        switch self {
        case .pending: return "FACC15"; case .confirmed: return "22C55E"
        case .packed: return "3B82F6"; case .delivered: return "16A34A"
        case .cancelled: return "EF4444"
        }
    }
}

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case feed      = "Feed"
    case medicine  = "Medicine"
    case transport = "Transport"
    case equipment = "Equipment"
    case utilities = "Utilities"
    case labor     = "Labor"
    case other     = "Other"
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .feed: return "🌽"; case .medicine: return "💊"; case .transport: return "🚛"
        case .equipment: return "🔧"; case .utilities: return "💡"; case .labor: return "👷"
        case .other: return "📦"
        }
    }
}

enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case cleaning    = "Cleaning"
    case feeding     = "Feeding"
    case health      = "Health Check"
    case transport   = "Transport"
    case maintenance = "Maintenance"
    case other       = "Other"
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .cleaning: return "🧹"; case .feeding: return "🌾"; case .health: return "❤️‍🩹"
        case .transport: return "🚛"; case .maintenance: return "🔧"; case .other: return "📋"
        }
    }
}

enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low    = "Low"
    case medium = "Medium"
    case high   = "High"
    var id: String { rawValue }
    var colorHex: String {
        switch self { case .low: return "22C55E"; case .medium: return "FACC15"; case .high: return "EF4444" }
    }
}

enum AlertType: String, Codable, CaseIterable, Identifiable {
    case risk          = "Risk"
    case missed        = "Missed"
    case checkRequired = "Check Required"
    case lowStock      = "Low Stock"
    case expiringSoon  = "Expiring Soon"
    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .risk: return "⚠️"; case .missed: return "❌"; case .checkRequired: return "🔍"
        case .lowStock: return "📉"; case .expiringSoon: return "⏰"
        }
    }
    var colorHex: String {
        switch self {
        case .risk, .missed: return "EF4444"
        case .checkRequired: return "FACC15"
        case .lowStock, .expiringSoon: return "F97316"
        }
    }
}

enum CalendarEventType: String, Codable, CaseIterable, Identifiable {
    case care      = "Care"
    case feeding   = "Feeding"
    case treatment = "Treatment"
    case transport = "Transport"
    case other     = "Other"
    var id: String { rawValue }
    var colorHex: String {
        switch self {
        case .care: return "22C55E"; case .feeding: return "FACC15"; case .treatment: return "EF4444"
        case .transport: return "3B82F6"; case .other: return "B45309"
        }
    }
    var emoji: String {
        switch self {
        case .care: return "❤️"; case .feeding: return "🌽"; case .treatment: return "💊"
        case .transport: return "🚛"; case .other: return "📅"
        }
    }
}

enum HistoryAction: String, Codable {
    case created   = "Created"
    case updated   = "Updated"
    case completed = "Completed"
    case deleted   = "Deleted"
}

// MARK: - Models

struct BirdGroup: Identifiable, Codable, Equatable {
    var id        = UUID()
    var name      : String
    var birdType  : BirdType
    var count     : Int
    var ageWeeks  : Int
    var coopId    : UUID?
    var notes     : String = ""
    var status    : GroupStatus = .healthy
    var photoData : Data? = nil
    var createdAt : Date = Date()
    var updatedAt : Date = Date()
}

struct Coop: Identifiable, Codable, Equatable {
    var id        = UUID()
    var name      : String
    var capacity  : Int
    var condition : CoopCondition = .good
    var notes     : String = ""
    var createdAt : Date = Date()
}

struct ProductionRecord: Identifiable, Codable, Equatable {
    var id        = UUID()
    var groupId   : UUID?
    var date      : Date
    var quantity  : Double
    var category  : ProductionCategory
    var eggGrade  : EggGrade? = nil
    var notes     : String = ""
    var photoData : Data? = nil
    var createdAt : Date = Date()
}

struct SortedBatch: Identifiable, Codable, Equatable {
    var id        = UUID()
    var recordId  : UUID
    var date      : Date
    var premium   : Int = 0
    var first     : Int = 0
    var second    : Int = 0
    var cracked   : Int = 0
    var notes     : String = ""
    var createdAt : Date = Date()
    var total: Int { premium + first + second + cracked }
}

struct StorageItem: Identifiable, Codable, Equatable {
    var id         = UUID()
    var category   : ProductionCategory
    var quantity   : Double
    var dateAdded  : Date
    var expiryDate : Date? = nil
    var notes      : String = ""
    var createdAt  : Date = Date()
    var unit: String { category.unit }
    var isExpiringSoon: Bool {
        guard let exp = expiryDate else { return false }
        return exp.timeIntervalSinceNow < 86400 * 3 && exp > Date()
    }
    var isExpired: Bool {
        guard let exp = expiryDate else { return false }
        return exp < Date()
    }
}

struct Customer: Identifiable, Codable, Equatable {
    var id        = UUID()
    var name      : String
    var phone     : String = ""
    var email     : String = ""
    var address   : String = ""
    var notes     : String = ""
    var createdAt : Date = Date()
}

struct OrderItem: Identifiable, Codable, Equatable {
    var id           = UUID()
    var category     : ProductionCategory
    var quantity     : Double
    var pricePerUnit : Double
    var notes        : String = ""
    var total: Double { quantity * pricePerUnit }
}

struct Order: Identifiable, Codable, Equatable {
    var id           = UUID()
    var customerId   : UUID
    var date         : Date
    var deliveryDate : Date? = nil
    var status       : OrderStatus = .pending
    var items        : [OrderItem] = []
    var notes        : String = ""
    var createdAt    : Date = Date()
    var updatedAt    : Date = Date()
    var total: Double { items.reduce(0) { $0 + $1.total } }
}

struct Sale: Identifiable, Codable, Equatable {
    var id         = UUID()
    var orderId    : UUID? = nil
    var customerId : UUID? = nil
    var date       : Date
    var items      : [OrderItem] = []
    var notes      : String = ""
    var createdAt  : Date = Date()
    var total: Double { items.reduce(0) { $0 + $1.total } }
}

struct Expense: Identifiable, Codable, Equatable {
    var id        = UUID()
    var category  : ExpenseCategory
    var amount    : Double
    var date      : Date
    var notes     : String = ""
    var createdAt : Date = Date()
}

struct FarmTask: Identifiable, Codable, Equatable {
    var id          = UUID()
    var title       : String
    var category    : TaskCategory = .other
    var priority    : TaskPriority = .medium
    var dueDate     : Date
    var isCompleted : Bool = false
    var completedAt : Date? = nil
    var notes       : String = ""
    var groupId     : UUID? = nil
    var createdAt   : Date = Date()
}

struct FarmAlert: Identifiable, Codable, Equatable {
    var id          = UUID()
    var type        : AlertType
    var title       : String
    var message     : String
    var date        : Date
    var isResolved  : Bool = false
    var snoozedUntil: Date? = nil
    var createdAt   : Date = Date()
    var isActive: Bool {
        if isResolved { return false }
        if let snooze = snoozedUntil { return snooze < Date() }
        return true
    }
}

struct CalendarEvent: Identifiable, Codable, Equatable {
    var id          = UUID()
    var title       : String
    var type        : CalendarEventType = .other
    var date        : Date
    var endDate     : Date? = nil
    var notes       : String = ""
    var groupId     : UUID? = nil
    var isCompleted : Bool = false
    var createdAt   : Date = Date()
}

struct FarmNote: Identifiable, Codable, Equatable {
    var id        = UUID()
    var title     : String
    var content   : String = ""
    var photoData : Data? = nil
    var groupId   : UUID? = nil
    var date      : Date
    var createdAt : Date = Date()
}

struct HistoryEntry: Identifiable, Codable, Equatable {
    var id         = UUID()
    var action     : HistoryAction
    var entityType : String
    var entityName : String
    var date       : Date = Date()
    var details    : String = ""
}
