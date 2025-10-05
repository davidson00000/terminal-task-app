import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var themeManager = ThemeManager()
    @StateObject private var commandHistory = CommandHistory()

    @State private var logs: [LogEntry] = []
    @State private var input: String = ""
    @FocusState private var isInputFocused: Bool

    private var parser: CommandParser {
        CommandParser(modelContext: modelContext, themeManager: themeManager, onClear: clearLogs)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                TerminalView(logs: logs, theme: themeManager.currentTheme)

                Divider()
                    .background(Color(hex: "#00ff00"))

                CommandBarView(
                    input: $input,
                    onSubmit: submitCommand,
                    onCommandClick: executeCommand,
                    theme: themeManager.currentTheme,
                    isInputFocused: $isInputFocused
                )
            }
        }
        .preferredColorScheme(.dark)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            showWelcome()
            isInputFocused = true
        }
        .onTapGesture {
            isInputFocused = true
        }
    }

    private func showWelcome() {
        logs.append(LogEntry(command: "", line: .plain(WelcomeMessage.message), ts: Date()))
    }

    private func submitCommand() {
        let cmd = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cmd.isEmpty else { return }

        commandHistory.add(cmd)
        let outputs = parser.parse(cmd)

        if outputs.isEmpty {
            // Command like "clear" that doesn't produce output
        } else {
            for output in outputs {
                logs.append(LogEntry(command: cmd, line: output, ts: Date()))
            }
        }

        // Trim logs to max 200
        if logs.count > 200 {
            logs.removeFirst(logs.count - 200)
        }

        input = ""
        commandHistory.reset()
    }

    private func executeCommand(_ cmd: String) {
        let outputs = parser.parse(cmd)
        for output in outputs {
            logs.append(LogEntry(command: cmd, line: output, ts: Date()))
        }

        if logs.count > 200 {
            logs.removeFirst(logs.count - 200)
        }
    }

    private func clearLogs() {
        logs.removeAll()
        showWelcome()
    }
}
