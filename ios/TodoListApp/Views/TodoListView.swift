import SwiftUI

struct TodoListView: View {
    @EnvironmentObject private var store: TodoStore
    @State private var searchText = ""
    @State private var isShowingEditor = false
    @State private var editableTodo = TodoItem(title: "", notes: "", dueDate: nil)
    @State private var sortOrder: SortOrder = .dueDate
    @State private var showOnlyIncomplete = false

    enum SortOrder: String, CaseIterable {
        case dueDate
        case priority
        case title

        var label: String {
            switch self {
            case .dueDate: return "Due date"
            case .priority: return "Priority"
            case .title: return "Title"
            }
        }
    }

    private var filteredTodos: [TodoItem] {
        let base = showOnlyIncomplete ? store.todos.filter { !$0.isComplete } : store.todos
        let searched = searchText.isEmpty ? base : base.filter { todo in
            todo.title.localizedCaseInsensitiveContains(searchText) ||
            todo.notes.localizedCaseInsensitiveContains(searchText)
        }

        return searched.sorted { lhs, rhs in
            switch sortOrder {
            case .dueDate:
                switch (lhs.dueDate, rhs.dueDate) {
                case let (l?, r?):
                    if l == r {
                        return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
                    }
                    return l < r
                case (.some, .none):
                    return true
                case (.none, .some):
                    return false
                default:
                    return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
                }
            case .priority:
                if lhs.priority == rhs.priority {
                    switch (lhs.dueDate, rhs.dueDate) {
                    case let (l?, r?):
                        if l == r {
                            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
                        }
                        return l < r
                    case (.some, .none):
                        return true
                    case (.none, .some):
                        return false
                    default:
                        return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
                    }
                }
                return lhs.priority.sortOrder < rhs.priority.sortOrder
            case .title:
                return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if filteredTodos.isEmpty {
                    EmptyStateView(action: presentNewTodo)
                } else {
                    List {
                        ForEach(filteredTodos) { todo in
                            TodoRowView(todo: todo)
                                .contentShape(Rectangle())
                                .onTapGesture { presentEditor(for: todo) }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        withAnimation { store.toggleCompletion(for: todo) }
                                    } label: {
                                        Label(todo.isComplete ? "Mark Incomplete" : "Mark Complete",
                                              systemImage: todo.isComplete ? "circle" : "checkmark")
                                    }
                                    .tint(.accentColor)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        delete(todo: todo)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        store.duplicate(todo: todo)
                                    } label: {
                                        Label("Duplicate", systemImage: "plus.square.on.square")
                                    }
                                    .tint(.orange)
                                }
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Todos")
            .toolbar { toolbarContent }
            .searchable(text: $searchText, prompt: "Search todos")
            .sheet(isPresented: $isShowingEditor) {
                NavigationStack {
                    TodoEditorView(todo: $editableTodo)
                        .navigationTitle(editableTodo.title.isEmpty ? "New Todo" : "Edit Todo")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { dismissEditor() }
                            }

                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save", action: persistEditorChanges)
                                    .disabled(editableTodo.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }
                }
            }
            .animation(.default, value: filteredTodos)
        }
    }

    @MainActor
    private func delete(todo: TodoItem) {
        guard let index = store.todos.firstIndex(of: todo) else { return }
        withAnimation {
            store.delete(at: IndexSet(integer: index))
        }
    }

    @MainActor
    private func deleteItems(at offsets: IndexSet) {
        var indexSet = IndexSet()
        for offset in offsets {
            guard offset < filteredTodos.count else { continue }
            let todo = filteredTodos[offset]
            if let originalIndex = store.todos.firstIndex(of: todo) {
                indexSet.insert(originalIndex)
            }
        }

        guard !indexSet.isEmpty else { return }
        withAnimation {
            store.delete(at: indexSet)
        }
    }

    private func presentEditor(for todo: TodoItem) {
        editableTodo = todo
        isShowingEditor = true
    }

    private func presentNewTodo() {
        editableTodo = TodoItem(title: "", notes: "", dueDate: nil)
        isShowingEditor = true
    }

    private func dismissEditor() {
        isShowingEditor = false
    }

    private func persistEditorChanges() {
        store.save(todo: editableTodo)
        isShowingEditor = false
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Menu {
                Picker("Sort by", selection: $sortOrder) {
                    ForEach(SortOrder.allCases, id: \.self) { order in
                        Label(order.label, systemImage: order.systemImageName)
                            .tag(order)
                    }
                }

                Toggle(isOn: $showOnlyIncomplete) {
                    Label("Show only incomplete", systemImage: "line.3.horizontal.decrease.circle")
                }
            } label: {
                Label("Options", systemImage: "line.3.horizontal.decrease")
            }
        }

        ToolbarItem(placement: .navigationBarTrailing) {
            Button(action: presentNewTodo) {
                Label("New Todo", systemImage: "plus")
            }
            .accessibilityIdentifier("addTodoButton")
        }
    }
}

private extension TodoItem.Priority {
    var sortOrder: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

private extension TodoListView.SortOrder {
    var systemImageName: String {
        switch self {
        case .dueDate: return "calendar"
        case .priority: return "flag"
        case .title: return "textformat" 
        }
    }
}

#Preview {
    TodoListView()
        .environmentObject(TodoStore())
}
