import Foundation
import SwiftData
import UIKit

class CommandParser {
    private let modelContext: ModelContext
    private let themeManager: ThemeManager
    private let onClear: () -> Void
    private let maxLogEntries = 200

    init(modelContext: ModelContext, themeManager: ThemeManager, onClear: @escaping () -> Void) {
        self.modelContext = modelContext
        self.themeManager = themeManager
        self.onClear = onClear
    }

    func parse(_ input: String) -> [OutputLine] {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let parts = trimmed.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard let command = parts.first else { return [] }

        switch command.lowercased() {
        case "add":
            return handleAdd(parts: parts)
        case "ls", "list":
            return handleLs()
        case "rm", "delete":
            return handleRm(parts: parts)
        case "search":
            return handleSearch(parts: parts)
        case "theme":
            return handleTheme(parts: parts)
        case "clear":
            onClear()
            return []
        case "help":
            return [.markdown(HelpContent.markdown)]
        case "info":
            return [.markdown(InfoContent.markdown)]
        case "exit":
            return [.plain("Exit command received. On iOS, this app cannot close itself.\nUse the home gesture or button to exit.")]
        default:
            return [.error("Command not found: \(command). Type 'help' for a list of commands.")]
        }
    }

    // MARK: - Command Handlers

    private func handleAdd(parts: [String]) -> [OutputLine] {
        guard parts.count > 1 else {
            return [.error("Error: 'add' command requires an argument. Usage: add <task> [-d <date>]")]
        }

        var taskText = ""
        var dueDate: String?
        var inDate = false

        for (i, part) in parts.enumerated() {
            if i == 0 { continue } // skip "add"
            if part == "-d" {
                inDate = true
                continue
            }
            if inDate {
                dueDate = part
                inDate = false
            } else {
                if !taskText.isEmpty {
                    taskText += " "
                }
                taskText += part
            }
        }

        guard !taskText.isEmpty else {
            return [.error("Error: Task description cannot be empty.")]
        }

        if let date = dueDate {
            let regex = try? NSRegularExpression(pattern: "^\\d{8}$")
            if regex?.firstMatch(in: date, range: NSRange(date.startIndex..., in: date)) == nil {
                return [.error("Error: Date format is invalid. Please use 8 digits (YYYYMMDD).")]
            }
        }

        let newId = generateUniqueId()
        let task = TaskEntity(id: newId, text: taskText, due: dueDate)
        modelContext.insert(task)
        try? modelContext.save()

        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        if let date = dueDate {
            return [.plain("Task added: \"\(taskText)\" with due date: \(date)")]
        } else {
            return [.plain("Task added: \"\(taskText)\"")]
        }
    }

    private func handleLs() -> [OutputLine] {
        let descriptor = FetchDescriptor<TaskEntity>(sortBy: [SortDescriptor(\.id)])
        guard let tasks = try? modelContext.fetch(descriptor) else {
            return [.error("Error fetching tasks.")]
        }

        if tasks.isEmpty {
            return [.plain("No tasks found.")]
        }

        var rows: [String] = []
        rows.append("\(pad("ID", 6)) \(pad("DUE", 10)) TEXT")
        for t in tasks {
            rows.append("\(pad(String(t.id), 6)) \(pad(t.due ?? "---", 10)) \(t.text)")
        }

        return [.plain(rows.joined(separator: "\n"))]
    }

    private func handleRm(parts: [String]) -> [OutputLine] {
        guard parts.count > 1 else {
            return [.error("Error: 'rm' command requires an ID. Usage: rm <id>")]
        }

        let idString = parts[1]
        guard let targetId = Int(idString) else {
            return [.error("Error: Invalid ID '\(idString)'.")]
        }

        let descriptor = FetchDescriptor<TaskEntity>(predicate: #Predicate { $0.id == targetId })
        guard let tasks = try? modelContext.fetch(descriptor), let task = tasks.first else {
            return [.error("No such id: \(targetId)")]
        }

        modelContext.delete(task)
        try? modelContext.save()

        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        return [.plain("Task \(targetId) deleted.")]
    }

    private func handleSearch(parts: [String]) -> [OutputLine] {
        guard parts.count > 1 else {
            return [.error("Error: 'search' command requires a query. Usage: search <query>")]
        }

        let query = parts.dropFirst().joined(separator: " ").lowercased()
        let descriptor = FetchDescriptor<TaskEntity>()
        guard let allTasks = try? modelContext.fetch(descriptor) else {
            return [.error("Error fetching tasks.")]
        }

        // Case-insensitive search
        let results = allTasks.filter { $0.text.lowercased().contains(query) }

        if results.isEmpty {
            return [.plain("No tasks found.")]
        }

        var rows: [String] = []
        rows.append("\(pad("ID", 6)) \(pad("DUE", 10)) TEXT")
        for t in results {
            rows.append("\(pad(String(t.id), 6)) \(pad(t.due ?? "---", 10)) \(t.text)")
        }

        return [.plain(rows.joined(separator: "\n"))]
    }

    private func handleTheme(parts: [String]) -> [OutputLine] {
        guard parts.count > 1 else {
            return [.error("Usage: theme list | theme set <name>")]
        }

        let subcommand = parts[1].lowercased()
        switch subcommand {
        case "list":
            let themeList = Theme.allThemes.map { "• \($0.name)" }.joined(separator: "\n")
            return [.markdown("**Available themes:**\n\n\(themeList)")]
        case "set":
            guard parts.count > 2 else {
                return [.error("Usage: theme set <name>")]
            }
            let themeName = parts[2]
            if themeManager.setTheme(named: themeName) {
                return [.plain("Theme set to '\(themeName)'.")]
            } else {
                return [.error("Error: Theme '\(themeName)' not found.")]
            }
        default:
            return [.error("Usage: theme list | theme set <name>")]
        }
    }

    // MARK: - Helpers

    private func pad(_ s: String, _ w: Int) -> String {
        let n = s.count
        return n >= w ? s : s + String(repeating: " ", count: w - n)
    }

    private func generateUniqueId() -> Int {
        let descriptor = FetchDescriptor<TaskEntity>()
        let existingTasks = (try? modelContext.fetch(descriptor)) ?? []
        let existingIds = Set(existingTasks.map { $0.id })

        var newId: Int
        repeat {
            newId = Int.random(in: 1000...9999)
        } while existingIds.contains(newId)

        return newId
    }
}
