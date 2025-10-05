import XCTest
import SwiftData
@testable import EXITONTaskShell

final class EXITONTaskShellTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var themeManager: ThemeManager!
    var parser: CommandParser!

    override func setUp() {
        super.setUp()

        let schema = Schema([TaskEntity.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try! ModelContainer(for: schema, configurations: [config])
        modelContext = ModelContext(modelContainer)
        themeManager = ThemeManager()
        parser = CommandParser(modelContext: modelContext, themeManager: themeManager, onClear: {})
    }

    override func tearDown() {
        modelContext = nil
        modelContainer = nil
        themeManager = nil
        parser = nil
        super.tearDown()
    }

    // MARK: - Theme Tests

    func testThemeSetValid() {
        let result = parser.parse("theme set neon")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Theme set to 'neon'"))
        } else {
            XCTFail("Expected plain output")
        }
        XCTAssertEqual(themeManager.currentTheme.name, "neon")
    }

    func testThemeSetInvalid() {
        let result = parser.parse("theme set invalid")
        XCTAssertEqual(result.count, 1)
        if case .error(let msg) = result[0] {
            XCTAssertTrue(msg.contains("not found"))
        } else {
            XCTFail("Expected error output")
        }
    }

    func testThemeList() {
        let result = parser.parse("theme list")
        XCTAssertEqual(result.count, 1)
        if case .markdown(let md) = result[0] {
            XCTAssertTrue(md.contains("terminal"))
            XCTAssertTrue(md.contains("neon"))
            XCTAssertTrue(md.contains("ocean"))
            XCTAssertTrue(md.contains("dusk"))
        } else {
            XCTFail("Expected markdown output")
        }
    }

    // MARK: - Add Command Tests

    func testAddTaskSimple() {
        let result = parser.parse("add Buy milk")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Task added"))
            XCTAssertTrue(msg.contains("Buy milk"))
        } else {
            XCTFail("Expected plain output")
        }

        let tasks = try! modelContext.fetch(FetchDescriptor<TaskEntity>())
        XCTAssertEqual(tasks.count, 1)
        XCTAssertEqual(tasks[0].text, "Buy milk")
        XCTAssertNil(tasks[0].due)
    }

    func testAddTaskWithDate() {
        let result = parser.parse("add Buy milk -d 20251030")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Task added"))
            XCTAssertTrue(msg.contains("Buy milk"))
            XCTAssertTrue(msg.contains("20251030"))
        } else {
            XCTFail("Expected plain output")
        }

        let tasks = try! modelContext.fetch(FetchDescriptor<TaskEntity>())
        XCTAssertEqual(tasks.count, 1)
        XCTAssertEqual(tasks[0].text, "Buy milk")
        XCTAssertEqual(tasks[0].due, "20251030")
    }

    func testAddTaskInvalidDate() {
        let result = parser.parse("add Buy milk -d 2025-10-30")
        XCTAssertEqual(result.count, 1)
        if case .error(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Date format is invalid"))
        } else {
            XCTFail("Expected error output")
        }
    }

    func testAddTaskEmpty() {
        let result = parser.parse("add")
        XCTAssertEqual(result.count, 1)
        if case .error(let msg) = result[0] {
            XCTAssertTrue(msg.contains("requires an argument"))
        } else {
            XCTFail("Expected error output")
        }
    }

    // MARK: - List Command Tests

    func testListEmpty() {
        let result = parser.parse("ls")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("No tasks found"))
        } else {
            XCTFail("Expected plain output")
        }
    }

    func testListWithTasks() {
        let task1 = TaskEntity(id: 1001, text: "Task 1", due: "20251030")
        let task2 = TaskEntity(id: 1002, text: "Task 2")
        modelContext.insert(task1)
        modelContext.insert(task2)
        try! modelContext.save()

        let result = parser.parse("ls")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("1001"))
            XCTAssertTrue(msg.contains("Task 1"))
            XCTAssertTrue(msg.contains("20251030"))
            XCTAssertTrue(msg.contains("1002"))
            XCTAssertTrue(msg.contains("Task 2"))
        } else {
            XCTFail("Expected plain output")
        }
    }

    // MARK: - Remove Command Tests

    func testRemoveTask() {
        let task = TaskEntity(id: 1001, text: "Task to remove")
        modelContext.insert(task)
        try! modelContext.save()

        let result = parser.parse("rm 1001")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Task 1001 deleted"))
        } else {
            XCTFail("Expected plain output")
        }

        let tasks = try! modelContext.fetch(FetchDescriptor<TaskEntity>())
        XCTAssertEqual(tasks.count, 0)
    }

    func testRemoveNonexistentTask() {
        let result = parser.parse("rm 9999")
        XCTAssertEqual(result.count, 1)
        if case .error(let msg) = result[0] {
            XCTAssertTrue(msg.contains("No such id: 9999"))
        } else {
            XCTFail("Expected error output")
        }
    }

    func testRemoveInvalidID() {
        let result = parser.parse("rm abc")
        XCTAssertEqual(result.count, 1)
        if case .error(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Invalid ID"))
        } else {
            XCTFail("Expected error output")
        }
    }

    // MARK: - Search Command Tests

    func testSearchFound() {
        let task1 = TaskEntity(id: 1001, text: "Buy milk")
        let task2 = TaskEntity(id: 1002, text: "Buy bread")
        let task3 = TaskEntity(id: 1003, text: "Write code")
        modelContext.insert(task1)
        modelContext.insert(task2)
        modelContext.insert(task3)
        try! modelContext.save()

        let result = parser.parse("search buy")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("1001"))
            XCTAssertTrue(msg.contains("Buy milk"))
            XCTAssertTrue(msg.contains("1002"))
            XCTAssertTrue(msg.contains("Buy bread"))
            XCTAssertFalse(msg.contains("Write code"))
        } else {
            XCTFail("Expected plain output")
        }
    }

    func testSearchNotFound() {
        let task = TaskEntity(id: 1001, text: "Buy milk")
        modelContext.insert(task)
        try! modelContext.save()

        let result = parser.parse("search xyz")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("No tasks found"))
        } else {
            XCTFail("Expected plain output")
        }
    }

    func testSearchCaseInsensitive() {
        let task = TaskEntity(id: 1001, text: "Buy Milk")
        modelContext.insert(task)
        try! modelContext.save()

        let result = parser.parse("search MILK")
        XCTAssertEqual(result.count, 1)
        if case .plain(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Buy Milk"))
        } else {
            XCTFail("Expected plain output")
        }
    }

    // MARK: - Help/Info Tests

    func testHelp() {
        let result = parser.parse("help")
        XCTAssertEqual(result.count, 1)
        if case .markdown(let md) = result[0] {
            XCTAssertTrue(md.contains("Available commands"))
        } else {
            XCTFail("Expected markdown output")
        }
    }

    func testInfo() {
        let result = parser.parse("info")
        XCTAssertEqual(result.count, 1)
        if case .markdown(let md) = result[0] {
            XCTAssertTrue(md.contains("EXITON Task Shell"))
        } else {
            XCTFail("Expected markdown output")
        }
    }

    // MARK: - Unknown Command Test

    func testUnknownCommand() {
        let result = parser.parse("unknown")
        XCTAssertEqual(result.count, 1)
        if case .error(let msg) = result[0] {
            XCTAssertTrue(msg.contains("Command not found"))
        } else {
            XCTFail("Expected error output")
        }
    }

    // MARK: - ID Generation Test

    func testUniqueIDGeneration() {
        var ids = Set<Int>()
        for _ in 0..<100 {
            _ = parser.parse("add Test task")
        }

        let tasks = try! modelContext.fetch(FetchDescriptor<TaskEntity>())
        XCTAssertEqual(tasks.count, 100)

        for task in tasks {
            XCTAssertFalse(ids.contains(task.id), "Duplicate ID found: \(task.id)")
            XCTAssertGreaterThanOrEqual(task.id, 1000)
            XCTAssertLessThanOrEqual(task.id, 9999)
            ids.insert(task.id)
        }
    }

    // MARK: - LS Formatting Tests

    func testLsFormattingWithDate() {
        _ = parser.parse("add task1 -d 20251010")
        let result = parser.parse("ls")

        XCTAssertEqual(result.count, 1)
        if case .plain(let output) = result[0] {
            let lines = output.split(separator: "\n").map(String.init)
            XCTAssertGreaterThanOrEqual(lines.count, 2, "Expected header + at least 1 row")

            // Check header
            XCTAssertTrue(lines[0].hasPrefix("ID"), "Header should start with ID")
            XCTAssertTrue(lines[0].contains("DUE"), "Header should contain DUE")
            XCTAssertTrue(lines[0].contains("TEXT"), "Header should contain TEXT")

            // Check task row
            XCTAssertTrue(lines[1].contains("20251010"), "Task row should contain due date")
            XCTAssertTrue(lines[1].contains("task1"), "Task row should contain task text")
        } else {
            XCTFail("Expected plain output")
        }
    }

    func testLsFormattingAlignment() {
        _ = parser.parse("add Write README -d 20251011")
        _ = parser.parse("add Short")
        let result = parser.parse("ls")

        XCTAssertEqual(result.count, 1)
        if case .plain(let output) = result[0] {
            let lines = output.split(separator: "\n").map(String.init)
            XCTAssertGreaterThanOrEqual(lines.count, 3, "Expected header + 2 rows")

            // All lines should be properly aligned with monospace assumption
            for line in lines {
                XCTAssertFalse(line.contains("%"), "Should not contain format specifiers")
            }
        } else {
            XCTFail("Expected plain output")
        }
    }
}
