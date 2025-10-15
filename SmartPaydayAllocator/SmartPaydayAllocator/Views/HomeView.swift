import SwiftUI

struct HomeView: View {
    var body: some View {
        // `NavigationStack` manages the navigation history for our SwiftUI screens.
        NavigationStack {
            VStack(spacing: 32) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Smart Payday Allocator")
                        .font(.largeTitle.bold())
                    Text("Organize your income and recurring bills with confidence.")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 16) {
                    NavigationLink {
                        BillFormView(
                            bill: Bill(name: "", amount: .zero, dueDate: .now),
                            isNew: true
                        )
                    } label: {
                        Label("Add Bill", systemImage: "plus.circle.fill")
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    NavigationLink {
                        BillsListView()
                    } label: {
                        Label("View Bills", systemImage: "list.bullet")
                            .font(.title3)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Home")
        }
    }
}

#Preview {
    HomeView()
}
