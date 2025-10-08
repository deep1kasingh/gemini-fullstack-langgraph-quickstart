import SwiftUI

struct EmptyStateView: View {
    var action: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "checklist")
                .font(.system(size: 64, weight: .semibold))
                .foregroundStyle(.secondary)

            VStack(spacing: 8) {
                Text("All clear!")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("Add your first task to get started.")
                    .foregroundStyle(.secondary)
            }

            Button(action: action) {
                Label("Create Todo", systemImage: "plus.circle.fill")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
}

#Preview {
    EmptyStateView(action: {})
}
