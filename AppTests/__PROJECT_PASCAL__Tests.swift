import XCTest
import SwiftData
@testable import __PROJECT_PASCAL__

final class __PROJECT_PASCAL__Tests: XCTestCase {
    var container: ModelContainer!

    override func setUpWithError() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: Item.self, configurations: config)
    }

    @MainActor
    func testItemRoundTrip() throws {
        let context = container.mainContext
        let item = Item(title: "hello")
        context.insert(item)
        try context.save()

        let descriptor = FetchDescriptor<Item>()
        let items = try context.fetch(descriptor)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.title, "hello")
    }
}
