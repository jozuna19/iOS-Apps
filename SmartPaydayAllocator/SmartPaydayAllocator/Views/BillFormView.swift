import SwiftUI
import SwiftData

struct BillFormView: View {
    /// `@Environment` lets us tap into shared system values like dismissal and data storage.
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    /// `@Bindable` keeps this model in sync with SwiftData while the form edits it.
    @Bindable var bill: Bill
    let isNew: Bool

    /// `@State` stores temporary UI state that belongs to this view only.
    @State private var amountText: String
    @State private var categoryText: String
    @State private var errorMessage: String?
    @State private var isShowingError = false

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .currency
        formatter.generatesDecimalNumbers = true
        return formatter
    }()

    init(bill: Bill, isNew: Bool) {
        self._bill = Bindable(wrappedValue: bill)
        self.isNew = isNew
        _amountText = State(initialValue: Self.currencyFormatter.string(from: NSDecimalNumber(decimal: bill.amount)) ?? "")
        _categoryText = State(initialValue: bill.category ?? "")
    }

    var body: some View {
        Form {
            Section("Bill Details") {
                TextField("Name", text: $bill.name)

                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)

                DatePicker("Due Date", selection: $bill.dueDate, displayedComponents: .date)

                TextField("Category", text: $categoryText)

                Picker("Recurrence", selection: $bill.recurrence) {
                    ForEach(BillRecurrence.allCases) { recurrence in
                        Text(recurrence.displayName).tag(recurrence)
                    }
                }

                Toggle("Auto Pay Enabled", isOn: $bill.isAutoPay)
            }
        }
        .navigationTitle(isNew ? "Add Bill" : "Edit Bill")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    saveBill()
                }
                .bold()
            }
        }
        .onChange(of: categoryText) { _, newValue in
            bill.category = newValue.isEmpty ? nil : newValue
        }
        .alert("Unable to Save", isPresented: $isShowingError, presenting: errorMessage) { _ in
            Button("OK", role: .cancel) { }
        } message: { message in
            Text(message)
        }
    }

    private func saveBill() {
        // Simple validation keeps user input clean before we touch SwiftData.
        let trimmedName = bill.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            presentError("Please provide a name for the bill.")
            return
        }

        guard let amountNumber = BillFormView.currencyFormatter.number(from: amountText) ?? NumberFormatter.fallbackNumber(from: amountText) else {
            presentError("Please enter a valid amount in USD.")
            return
        }

        bill.name = trimmedName
        bill.amount = amountNumber.decimalValue
        bill.category = categoryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : categoryText

        do {
            if isNew {
                context.insert(bill)
            }
            try context.save()
            dismiss()
        } catch {
            presentError("We couldn't save your bill. \(error.localizedDescription)")
        }
    }

    private func presentError(_ message: String) {
        errorMessage = message
        isShowingError = true
    }
}

private extension NumberFormatter {
    static func fallbackNumber(from string: String) -> NSNumber? {
        let sanitized = string
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\u{00a0}", with: "")
        let digitsOnly = sanitized
            .components(separatedBy: CharacterSet(charactersIn: "0123456789.-").inverted)
            .joined()
        return Double(digitsOnly).map(NSNumber.init(value:))
    }
}

#Preview {
    NavigationStack {
        BillFormView(bill: Bill(name: "Rent", amount: 1200, dueDate: .now), isNew: false)
    }
}
