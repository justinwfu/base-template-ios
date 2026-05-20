import Foundation
import SwiftData

/// Example SwiftData model. Replace with your real schema.
/// CloudKit requires every field to have a default value.
@Model
final class Item {
    var id: UUID = UUID()
    var title: String = ""
    var createdAt: Date = Date()

    init(title: String = "") {
        self.id = UUID()
        self.title = title
        self.createdAt = Date()
    }
}
