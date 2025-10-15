import SwiftUI
import SwiftData

struct BillsListView: View {
    /// `@Environment` exposes shared dependencies, such as the SwiftData context, from the surrounding view hierarchy.
    @Environment(\.modelContext) private var context

    /// `@Query` automatically keeps this collection in sync with the database.
    @Query(sort: \Bill.dueDate, order: .forward) private var bills: [Bill]
    /// `@State` tracks presentation state for the sheet local to this view.
    @State private var isPresentingAddSheet = false

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .currency
        formatter.generatesDecimalNumbers = true
        return formatter
    }()

    var body: some View {
        List {
            if bills.isEmpty {
                Section {
                    Text("No bills yet. Tap + to add your first bill.")
                        .foregroundStyle(.secondary)
                }
            } else {
                ForEach(bills) { bill in
                    NavigationLink {
                        BillFormView(bill: bill, isNew: false)
                    } label: {
                        BillRow(bill: bill)
                    }
                }
                .onDelete(perform: deleteBills)
            }
        }
        .navigationTitle("Bills")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isPresentingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add Bill")
            }
        }
        .sheet(isPresented: $isPresentingAddSheet) {
            NavigationStack {
                BillFormView(
                    bill: Bill(name: "", amount: .zero, dueDate: .now),
                    isNew: true
                )
            }
        }
    }

    private func deleteBills(at offsets: IndexSet) {
        for index in offsets {
            let bill = bills[index]
            delete(bill)
        }
    }

    private func delete(_ bill: Bill) {
        context.delete(bill)
        do {
            try context.save()
        } catch {
            // Basic error reporting for beginners: in a real app, surface this to the user.
            print("Failed to delete bill: \(error.localizedDescription)")
        }
    }
}

private struct BillRow: View {
    let bill: Bill

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(bill.name)
                    .font(.headline)
                Spacer()
                Text(Self.currency(for: bill.amount))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                Label(bill.dueDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if let category = bill.category, !category.isEmpty {
                    Text(category)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Text(bill.recurrence.displayName)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private static func currency(for amount: Decimal) -> String {
        let number = NSDecimalNumber(decimal: amount)
        return BillsListView.currencyFormatter.string(from: number) ?? "$0.00"
    }
}

#Preview {
    NavigationStack {
        BillsListView()
            .modelContainer(for: Bill.self, inMemory: true)
    }
}
