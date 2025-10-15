import Foundation
import SwiftData

@Model
final class Paycheck {
    var netAmount: Decimal
    var dateReceived: Date
    let createdAt: Date

    init(
        netAmount: Decimal,
        dateReceived: Date,
        createdAt: Date = Date()
    ) {
        self.netAmount = netAmount
        self.dateReceived = dateReceived
        self.createdAt = createdAt
    }
}
