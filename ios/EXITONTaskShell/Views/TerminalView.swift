import SwiftUI

struct TerminalView: View {
    let logs: [LogEntry]
    let theme: Theme
    @Namespace private var bottomID

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(logs) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            if !entry.command.isEmpty {
                                HStack(alignment: .top, spacing: 4) {
                                    Text(">")
                                        .foregroundColor(theme.primaryColor)
                                        .font(.system(.body, design: .monospaced))
                                    Text(entry.command)
                                        .foregroundColor(theme.textColor)
                                        .font(.system(.body, design: .monospaced))
                                }
                            }

                            switch entry.line {
                            case .plain(let text):
                                if !text.isEmpty {
                                    Text(text)
                                        .foregroundColor(theme.textColor)
                                        .font(.system(.body, design: .monospaced))
                                }
                            case .markdown(let md):
                                if let attributed = try? AttributedString(markdown: md) {
                                    Text(attributed)
                                        .foregroundColor(theme.textColor)
                                        .font(.system(.body, design: .monospaced))
                                } else {
                                    Text(md)
                                        .foregroundColor(theme.textColor)
                                        .font(.system(.body, design: .monospaced))
                                }
                            case .error(let err):
                                Text(err)
                                    .foregroundColor(.red)
                                    .font(.system(.body, design: .monospaced))
                            }
                        }
                    }

                    Color.clear
                        .frame(height: 1)
                        .id(bottomID)
                }
                .padding()
            }
            .onChange(of: logs.count) { _, _ in
                withAnimation {
                    proxy.scrollTo(bottomID, anchor: .bottom)
                }
            }
        }
    }
}
