import SwiftUI
import SwiftData

@main
struct EXITONTaskShellApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [TaskEntity.self])
    }
}
