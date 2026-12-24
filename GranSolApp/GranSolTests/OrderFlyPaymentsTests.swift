//
//  OrderFlyPaymentsTests.swift

@testable import GranSol
import Testing

struct OrderFlyPaymentsTests {
    @Test func `when order has no item payload is empty`() throws {
        // Arrange inputs: an empty MenuItems; instantiate the SUT
        let order = Order(items: [])
        
        // Act by reading the flyPaymentsPayload value
        let payload = order.flyPaymentsPayload
        
        // Assert they are empty
        #expect(payload.count == 1) // 仅包含一个键
        let items = try #require(payload["items"]) // items 键的值
        #expect(items.isEmpty)
    }
    
    @Test func `when order has items payload contains items`() throws {
        // Arrange inputs: an array of MenuItem; instantiate the SUT
        let order = Order(items: [
            .fixture(item: .fixture(name: "A")),
            .fixture(item: .fixture(name: "B")),
            .fixture(item: .fixture(name: "C")),
        ])
        
        // Act by reading the flyPaymentsPayload value
        let payload = order.flyPaymentsPayload
        
        // Assert payload contains all values
        #expect(payload.count == 1)
        let items = try #require(payload["items"])
        // Assert items key contains three values
        #expect(items.count == 3)
        #expect(items.contains("A"))
        #expect(items.contains("B"))
        #expect(items.contains("C"))
    }
}
