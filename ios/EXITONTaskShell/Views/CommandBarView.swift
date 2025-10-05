import SwiftUI

struct CommandBarView: View {
    @Binding var input: String
    let onSubmit: () -> Void
    let onCommandClick: (String) -> Void
    let theme: Theme
    @FocusState.Binding var isInputFocused: Bool

    private let shortcuts = [
        ("ls", false),
        ("add", true),
        ("rm", true),
        ("help", false),
        ("clear", false)
    ]

    var body: some View {
        VStack(spacing: 12) {
            // Input bar
            HStack(spacing: 8) {
                Text(">")
                    .foregroundColor(theme.primaryColor)
                    .font(.system(.body, design: .monospaced))

                TextField("", text: $input)
                    .foregroundColor(theme.textColor)
                    .font(.system(.body, design: .monospaced))
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .focused($isInputFocused)
                    .onSubmit {
                        onSubmit()
                    }
            }
            .padding(.horizontal)

            // Shortcut buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(shortcuts, id: \.0) { cmd, needsArgs in
                        Button(action: {
                            if needsArgs {
                                input = "\(cmd) "
                                isInputFocused = true
                            } else {
                                onCommandClick(cmd)
                            }
                        }) {
                            Text(cmd)
                                .font(.system(.footnote, design: .monospaced))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(theme.primaryColor, lineWidth: 1)
                                )
                                .foregroundColor(theme.primaryColor)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
    }
}
