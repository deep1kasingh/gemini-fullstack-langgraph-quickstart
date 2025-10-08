import Foundation

struct TodoItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var notes: String
    var dueDate: Date?
    var isComplete: Bool = false
    var priority: Priority = .medium

    var isOverdue: Bool {
        guard let dueDate else { return false }
        return !isComplete && dueDate < .now
    }

    enum Priority: String, Codable, CaseIterable, Identifiable {
        case low
        case medium
        case high

        var id: String { rawValue }

        var label: String {
            switch self {
            case .low: return "Low"
            case .medium: return "Medium"
            case .high: return "High"
            }
        }

        var systemImageName: String {
            switch self {
            case .low: return "arrow.down"
            case .medium: return "circle"
            case .high: return "exclamationmark"
            }
        }
    }
}

extension TodoItem {
    static let sampleData: [TodoItem] = [
        TodoItem(title: "Sketch the app architecture", notes: "Define store, views, and data flow.", dueDate: Calendar.current.date(byAdding: .day, value: 1, to: .now), priority: .high),
        TodoItem(title: "Implement persistence", notes: "Save tasks locally using JSON.", dueDate: Calendar.current.date(byAdding: .day, value: 2, to: .now), priority: .medium),
        TodoItem(title: "Polish UI", notes: "Add swipe actions, sorting, and accessible labels.", dueDate: nil, priority: .low)
    ]
}
