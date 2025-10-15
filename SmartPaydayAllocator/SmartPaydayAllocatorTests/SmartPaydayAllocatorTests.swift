import XCTest
@testable import SmartPaydayAllocator

final class SmartPaydayAllocatorTests: XCTestCase {
    func testBillInitialization() {
        let dueDate = Date()
        let bill = Bill(
            name: "Rent",
            amount: Decimal(string: "1200.00") ?? .zero,
            dueDate: dueDate,
            category: "Housing",
            recurrence: .monthly,
            isAutoPay: true
        )

        XCTAssertEqual(bill.name, "Rent")
        XCTAssertEqual(bill.amount, Decimal(string: "1200.00")!)
        XCTAssertEqual(bill.dueDate, dueDate)
        XCTAssertEqual(bill.category, "Housing")
        XCTAssertEqual(bill.recurrence, .monthly)
        XCTAssertTrue(bill.isAutoPay)
    }

    func testBillDefaultValues() {
        let bill = Bill(name: "Gym", amount: Decimal(string: "35.50") ?? .zero, dueDate: Date())

        XCTAssertEqual(bill.category, "General")
        XCTAssertEqual(bill.recurrence, .monthly)
        XCTAssertFalse(bill.isAutoPay)
    }

    func testPaycheckInitialization() {
        let now = Date()
        let paycheck = Paycheck(netAmount: Decimal(string: "2500.00") ?? .zero, dateReceived: now)

        XCTAssertEqual(paycheck.netAmount, Decimal(string: "2500.00")!)
        XCTAssertEqual(paycheck.dateReceived, now)
        XCTAssertNotNil(paycheck.createdAt)
    }
}
