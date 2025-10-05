import Foundation
import SwiftData

@Model
final class TaskEntity {
    @Attribute(.unique) var id: Int
    var text: String
    var due: String? // YYYYMMDD format

    init(id: Int, text: String, due: String? = nil) {
        self.id = id
        self.text = text
        self.due = due
    }
}
