import Foundation

class CommandHistory: ObservableObject {
    @Published var history: [String] = []
    private let maxHistory = 10
    private var currentIndex: Int?

    func add(_ command: String) {
        guard !command.isEmpty else { return }
        history.append(command)
        if history.count > maxHistory {
            history.removeFirst()
        }
        currentIndex = nil
    }

    func navigateUp() -> String? {
        guard !history.isEmpty else { return nil }
        if let index = currentIndex {
            if index > 0 {
                currentIndex = index - 1
                return history[currentIndex!]
            }
        } else {
            currentIndex = history.count - 1
            return history[currentIndex!]
        }
        return nil
    }

    func navigateDown() -> String? {
        guard let index = currentIndex else { return nil }
        if index < history.count - 1 {
            currentIndex = index + 1
            return history[currentIndex!]
        } else {
            currentIndex = nil
            return ""
        }
    }

    func reset() {
        currentIndex = nil
    }
}
