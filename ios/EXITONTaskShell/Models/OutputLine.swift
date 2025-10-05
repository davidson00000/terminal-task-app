import Foundation

enum OutputLine: Equatable {
    case plain(String)
    case markdown(String)
    case error(String)
}

struct LogEntry: Identifiable, Equatable {
    let id = UUID()
    let command: String
    let line: OutputLine
    let ts: Date

    static func == (lhs: LogEntry, rhs: LogEntry) -> Bool {
        lhs.id == rhs.id && lhs.command == rhs.command && lhs.line == rhs.line
    }
}
