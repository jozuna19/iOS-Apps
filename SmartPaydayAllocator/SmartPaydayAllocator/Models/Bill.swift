import Foundation
import SwiftData

/// `@Model` marks this type for storage in SwiftData, similar to how Core Data models work.
@Model
final class Bill {
    var name: String
    var amount: Decimal
    var dueDate: Date
    var category: String?
    var recurrence: BillRecurrence
    var isAutoPay: Bool
    let createdAt: Date

    init(
        name: String,
        amount: Decimal,
        dueDate: Date,
        category: String? = "General",
        recurrence: BillRecurrence = .monthly,
        isAutoPay: Bool = false,
        createdAt: Date = Date()
    ) {
        self.name = name
        self.amount = amount
        self.dueDate = dueDate
        self.category = category
        self.recurrence = recurrence
        self.isAutoPay = isAutoPay
        self.createdAt = createdAt
    }
}

enum BillRecurrence: String, Codable, CaseIterable, Identifiable {
    case monthly
    case biweekly
    case weekly
    case oneTime

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .monthly:
            return "Monthly"
        case .biweekly:
            return "Biweekly"
        case .weekly:
            return "Weekly"
        case .oneTime:
            return "One-Time"
        }
    }
}
