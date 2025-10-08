import Foundation

@MainActor
final class TodoStore: ObservableObject {
    @Published private(set) var todos: [TodoItem] = [] {
        didSet {
            Task { await persistTodos() }
        }
    }

    private let fileManager: FileManager
    private let persistenceURL: URL
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager

        let directory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first ??
            fileManager.temporaryDirectory
        persistenceURL = directory.appendingPathComponent("todos.json")
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        loadTodos()
    }

    func toggleCompletion(for todo: TodoItem) {
        guard let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        todos[index].isComplete.toggle()
    }

    func delete(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
    }

    func duplicate(todo: TodoItem) {
        guard let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        var copy = todo
        copy.id = UUID()
        copy.title += " Copy"
        todos.insert(copy, at: index + 1)
    }

    func save(todo: TodoItem) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index] = todo
        } else {
            todos.insert(todo, at: 0)
        }
    }

    // MARK: - Persistence

    private func loadTodos() {
        guard fileManager.fileExists(atPath: persistenceURL.path) else {
            todos = TodoItem.sampleData
            return
        }

        do {
            let data = try Data(contentsOf: persistenceURL)
            todos = try decoder.decode([TodoItem].self, from: data)
        } catch {
            print("⚠️ Failed to load todos: \(error.localizedDescription)")
            todos = TodoItem.sampleData
        }
    }

    private func persistTodos() async {
        do {
            let data = try encoder.encode(todos)
            try data.write(to: persistenceURL, options: [.atomic])
        } catch {
            print("⚠️ Failed to persist todos: \(error.localizedDescription)")
        }
    }
}
