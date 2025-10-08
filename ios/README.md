# iOS Todo List App

This directory contains a SwiftUI implementation of a fully offline Todo List app. It showcases:

- **SwiftUI** navigation using `NavigationStack` and sheets for creating and editing tasks.
- A shared `TodoStore` with JSON-based persistence for keeping tasks across launches.
- Search, filtering, and sorting controls to help prioritise work.
- Accessibility improvements such as labeled controls and descriptive icons.

## Project structure

```
ios/
└── TodoListApp/
    ├── Models/
    │   └── TodoItem.swift
    ├── Store/
    │   └── TodoStore.swift
    ├── Views/
    │   ├── EmptyStateView.swift
    │   ├── TodoEditorView.swift
    │   ├── TodoListView.swift
    │   └── TodoRowView.swift
    └── TodoListApp.swift
```

## Getting started

1. Open **Xcode 15** or newer on macOS 14 or later.
2. Create a new **App** project named `TodoListApp` using the SwiftUI template.
3. Replace the generated files with the contents of this directory, preserving the folder hierarchy.
4. Run the project on an iOS 17 simulator or device.

The app persists todos in `todos.json` inside the app's documents directory. The JSON file is created automatically the first time you run the app.

## Features

- Create, edit, duplicate, and delete tasks.
- Toggle completion status with swipe actions or the detail form.
- Set due dates and priorities; overdue tasks are highlighted in red.
- Search across titles and notes.
- Filter to show only incomplete tasks and sort by due date, priority, or title.

## Testing tips

- Use VoiceOver to confirm controls are accessible.
- With the simulator, enable **Debug → Toggle Slow Animations** to review transition states.
- Inspect the generated `todos.json` file via **Xcode → Devices and Simulators** if you need to verify persistence.
