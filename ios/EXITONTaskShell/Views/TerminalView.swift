import SwiftUI

struct TerminalView: View {
    let logs: [LogEntry]
    let theme: Theme
    @Namespace private var bottomID

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(logs) { entry in
                            VStack(alignment: .leading, spacing: 2) {
                                if !entry.command.isEmpty {
                                    HStack(alignment: .top, spacing: 4) {
                                        Text(">")
                                            .foregroundColor(Color(hex: "#00ff00"))
                                            .font(.system(size: 16, weight: .regular, design: .monospaced))
                                        Text(entry.command)
                                            .foregroundColor(Color(hex: "#00ff00"))
                                            .font(.system(size: 16, weight: .regular, design: .monospaced))
                                    }
                                }

                                switch entry.line {
                                case .plain(let text):
                                    if !text.isEmpty {
                                        Text(text)
                                            .foregroundColor(Color(hex: "#00ff00"))
                                            .font(.system(size: 16, weight: .regular, design: .monospaced))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                case .markdown(let md):
                                    if let attributed = try? AttributedString(markdown: md) {
                                        Text(attributed)
                                            .foregroundColor(Color(hex: "#00ff00"))
                                            .font(.system(size: 16, weight: .regular, design: .monospaced))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    } else {
                                        Text(md)
                                            .foregroundColor(Color(hex: "#00ff00"))
                                            .font(.system(size: 16, weight: .regular, design: .monospaced))
                                            .lineSpacing(2)
                                            .multilineTextAlignment(.leading)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                case .error(let err):
                                    Text(err)
                                        .foregroundColor(.red)
                                        .font(.system(size: 16, weight: .regular, design: .monospaced))
                                        .lineSpacing(2)
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }

                        Color.clear
                            .frame(height: 1)
                            .id(bottomID)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                .scrollIndicators(.hidden)
                .onChange(of: logs.count) { _, _ in
                    withAnimation {
                        proxy.scrollTo(bottomID, anchor: .bottom)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
