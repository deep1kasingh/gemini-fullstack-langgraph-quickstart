import SwiftUI

struct TodoEditorView: View {
    @Binding var todo: TodoItem
    @FocusState private var focusedField: Field?

    @State private var isDueDateEnabled: Bool

    private enum Field { case title, notes }

    init(todo: Binding<TodoItem>) {
        _todo = todo
        _isDueDateEnabled = State(initialValue: todo.wrappedValue.dueDate != nil)
    }

    var body: some View {
        Form {
            Section("Details") {
                TextField("Title", text: $todo.title)
                    .textInputAutocapitalization(.sentences)
                    .focused($focusedField, equals: .title)

                TextField("Notes", text: $todo.notes, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .focused($focusedField, equals: .notes)

                Picker("Priority", selection: $todo.priority) {
                    ForEach(TodoItem.Priority.allCases) { priority in
                        Label(priority.label, systemImage: priority.systemImageName)
                            .tag(priority)
                    }
                }
            }

            Section("Due date") {
                Toggle("Set due date", isOn: $isDueDateEnabled.animation())

                if isDueDateEnabled {
                    DatePicker("", selection: Binding(
                        get: { todo.dueDate ?? .now },
                        set: { todo.dueDate = $0 }
                    ), displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                }
            }

            Section("Status") {
                Toggle("Mark as complete", isOn: $todo.isComplete)
            }
        }
        .onAppear {
            if todo.title.isEmpty {
                focusedField = .title
            }
        }
        .onChange(of: isDueDateEnabled) { _, newValue in
            if !newValue { todo.dueDate = nil }
            else if todo.dueDate == nil { todo.dueDate = .now }
        }
    }
}

#Preview {
    TodoEditorView(todo: .constant(TodoItem.sampleData[0]))
}
