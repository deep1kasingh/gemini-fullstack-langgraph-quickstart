import SwiftUI

struct TodoRowView: View {
    let todo: TodoItem

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: todo.isComplete ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(todo.isComplete ? .green : .secondary)
                .imageScale(.large)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(todo.title)
                        .font(.headline)
                        .foregroundStyle(todo.isComplete ? .secondary : .primary)
                        .strikethrough(todo.isComplete)

                    Spacer()

                    PriorityBadge(priority: todo.priority)
                }

                if let dueDate = todo.dueDate {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                        Text(dueDate, format: Date.FormatStyle(date: .abbreviated, time: .shortened))
                    }
                    .font(.subheadline)
                    .foregroundStyle(todo.isOverdue ? .red : .secondary)
                    .accessibilityLabel(
                        Text("Due \(dueDate.formatted(date: .complete, time: .shortened))")
                    )
                }

                if !todo.notes.isEmpty {
                    Text(todo.notes)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private struct PriorityBadge: View {
    let priority: TodoItem.Priority

    var body: some View {
        Label(priority.label, systemImage: priority.systemImageName)
            .font(.caption)
            .labelStyle(.titleAndIcon)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(priorityBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .foregroundStyle(priorityForeground)
            .accessibilityLabel("Priority: \(priority.label)")
    }

    private var priorityForeground: Color {
        switch priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        }
    }

    private var priorityBackground: Color {
        priorityForeground.opacity(0.15)
    }
}

#Preview {
    List(TodoItem.sampleData) { todo in
        TodoRowView(todo: todo)
    }
}
