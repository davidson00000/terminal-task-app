import Foundation
import Combine

class ThemeManager: ObservableObject {
    @Published var currentTheme: Theme

    private let userDefaultsKey = "selectedTheme"

    init() {
        if let savedThemeName = UserDefaults.standard.string(forKey: userDefaultsKey),
           let theme = Theme.allThemes.first(where: { $0.name == savedThemeName }) {
            self.currentTheme = theme
        } else {
            self.currentTheme = Theme.defaultTheme
        }
    }

    func setTheme(_ theme: Theme) {
        currentTheme = theme
        UserDefaults.standard.set(theme.name, forKey: userDefaultsKey)
    }

    func setTheme(named name: String) -> Bool {
        if let theme = Theme.allThemes.first(where: { $0.name == name }) {
            setTheme(theme)
            return true
        }
        return false
    }
}
