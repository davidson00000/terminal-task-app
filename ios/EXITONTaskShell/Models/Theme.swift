import SwiftUI

struct Theme: Codable, Equatable {
    let name: String
    let background: String
    let text: String
    let primary: String
    let secondary: String

    var backgroundColor: Color {
        Color(hex: background)
    }

    var textColor: Color {
        Color(hex: text)
    }

    var primaryColor: Color {
        Color(hex: primary)
    }

    var secondaryColor: Color {
        Color(hex: secondary)
    }

    static let allThemes: [Theme] = [
        Theme(name: "terminal", background: "#000000", text: "#00ff00", primary: "#33ff33", secondary: "#ffffff"),
        Theme(name: "neon", background: "#0d0221", text: "#00f0ff", primary: "#ff00ff", secondary: "#fefefe"),
        Theme(name: "ocean", background: "#002b36", text: "#839496", primary: "#268bd2", secondary: "#eee8d5"),
        Theme(name: "dusk", background: "#282a36", text: "#f8f8f2", primary: "#bd93f9", secondary: "#ff79c6")
    ]

    static let defaultTheme = allThemes[0]
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6: // RGB
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255
        )
    }
}
