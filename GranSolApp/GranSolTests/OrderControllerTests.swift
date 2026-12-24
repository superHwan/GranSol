//
//  OrderControllerTests.swift

@testable import GranSol
import Testing

@MainActor
struct OrderControllerTests {
    @Test func `init with empty array`() {
        // Arrange + Act: instantiate the SUT (OrderController)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        // Assert: the items is empty
        #expect(orderController.order.items.isEmpty)
    }
    
    // MARK: add to order
    @Test func `adding a new menu item with quantity of 3 updates order`() throws {
        // Arrange: MenuItem, quantity(Int); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let expectedItem = MenuItem.fixture(name: "A")
        let expectedQuantity = 3
        
        // Act: operate on the OrderController to add a MenuItem to its order
        orderController.addToOrder(item: expectedItem, quantity: expectedQuantity)
        
        // Assert
        // Only one item was added
        #expect(orderController.order.items.count == 1)
        // The added item's name is the given one
        let orderItem = try #require(orderController.order.items.first)
        #expect(orderItem.item == expectedItem)
        // The added item's quantity is 3
        #expect(orderItem.quantity == expectedQuantity)
    }
    
    @Test func `adding an existing menu item increments its quantity`() {
        // Arrange: MenuItem, quantity(Int); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let expectedItem = MenuItem.fixture(name: "A")
        
        // Act: add a MenuItem to its order twice
        orderController.addToOrder(item: expectedItem)
        
        // Assert: only one item was added
        #expect(orderController.order.items.count == 1)
        // Assert: the added item's quantity is 1
        #expect(orderController.order.items.first?.quantity == 1)
        
        // Act: add
        orderController.addToOrder(item: expectedItem)
        // Assert: the added item's quantity is 2
        #expect(orderController.order.items.first?.quantity == 2)
    }
    
    
    // MARK: adjust quantity
    // increase
    @Test func `increasing quantity below max updates quantity only`() throws {
        // Arrange: added MenuItem(max3); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let item = MenuItem.fixture(stock: 3)
        
        orderController.addToOrder(item: item, quantity: 1)
        
        // Assert: only one item was added
        #expect(orderController.order.items.count == 1)
        // Assert: the added item's quantity is 1
        #expect(orderController.order.items.first?.quantity == 1)
        // Assert: the added item's max quantity is 3
        #expect(orderController.order.items.first?.item.stock == 3)
        
        // Act 1: operate on the OrderController to add a MenuItem once
        orderController.adjustQuantity(for: item, delta: 1)
        // Assert: the added item's quantity is 2
        #expect(orderController.order.items.first?.quantity == 2)
    }
    @Test func `trying to increase quantity above max keeps it at max`() throws {
        // Arrange: added MenuItem(max3); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let item = MenuItem.fixture(stock: 3)
        
        orderController.addToOrder(item: item, quantity: 1)
        
        // Assert: only one item was added
        #expect(orderController.order.items.count == 1)
        // Assert: the added item's quantity is 1
        #expect(orderController.order.items.first?.quantity == 1)
        // Assert: the added item's max quantity is 3
        #expect(orderController.order.items.first?.item.stock == 3)
        
        // Act 1: operate on the OrderController to add a MenuItem twice
        orderController.adjustQuantity(for: item, delta: 2)
        // Assert: the added item's quantity is 3
        #expect(orderController.order.items.first?.quantity == 3)
        
        // Act 2: operate on the OrderController to add a MenuItem once
        orderController.adjustQuantity(for: item, delta: 1)
        // Assert: the added item's quantity is 3
        #expect(orderController.order.items.first?.quantity == 3)
    }
    
    // decrease
    @Test func `reducing quantity of menu item but above zero updates quantity only`() {
        // Arrange: added MenuItem(2); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let item = MenuItem.fixture()
        
        orderController.addToOrder(item: item, quantity: 2)
        
        // Assert: only one item was added
        #expect(orderController.order.items.count == 1)
        // Assert: the added item's quantity is 2
        #expect(orderController.order.items.first?.quantity == 2)
        
        // Act: operate on the OrderController to reduce a MenuItem's quantity to one
        orderController.adjustQuantity(for: item, delta: -1)
        
        // Assert: the added item's quantity is 1
        #expect(orderController.order.items.first?.quantity == 1)
    }
    
    @Test func `reducing quantity of menu item to zero removes the item`() throws {
        // Arrange: added MenuItem(2); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let item = MenuItem.fixture()
        
        orderController.addToOrder(item: item, quantity: 2)
        
        // Assert: only one item was added
        #expect(orderController.order.items.count == 1)
        // Assert: the added item's quantity is 2
        #expect(orderController.order.items.first?.quantity == 2)
        
        // Act: operate on the OrderController to reduce a MenuItem's quantity to one
        orderController.adjustQuantity(for: item, delta: -1)
        
        // Assert: the added item's quantity is 1
        #expect(orderController.order.items.first?.quantity == 1)
        
        // Act: reduce to zero
        orderController.adjustQuantity(for: item, delta: -1)
        // Assert: the added item's has been removed
        #expect(orderController.order.items.count == 0)
    }
    
    
    // MARK: exist
    @Test func `when the specified item in order, return true`() {
        // Arrange: MenuItem, SUT; add the MenuItem
        let expectedItem = MenuItem.fixture(name: "B")
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        orderController.addToOrder(item: expectedItem)
        
        // Act + Assert: the order contains the added item
        #expect(orderController.isItemInOrder(expectedItem) == true)
    }
    
    // MARK: remove
    @Test func `removing menu item update order`() throws {
        // Arrange: MenuItems, SUT; adding the MenuItems
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let addedItem = MenuItem.fixture(name: "added") // 长期存在项目
        let deletedItem = MenuItem.fixture(name: "deleted") // 待删除项目
        let singleItem = MenuItem.fixture(name: "single") // 游离项目
        
        orderController.addToOrder(item: addedItem)
        orderController.addToOrder(item: deletedItem)
        
        // Assert: order contains two item
        #expect(orderController.order.items.count == 2)
        
        // Act 1: removing an existing MenuItem
        orderController.removeFromOrder(item: deletedItem)
        
        // Assert: delete succeed and Only one item left
        #expect(orderController.order.items.count == 1)
        let orderItem = try #require(orderController.order.items.first)
        #expect(orderItem.item == addedItem)
        
        // Act 2: removing a non-existing MenuItem
        // Asert: delete failed
        #expect(orderController.removeFromOrder(item: singleItem) == false)
    }
    
    // MARK: reset
    @Test func `reset makes order empty`() {
        // Arrange: MenuItems, SUT; adding the MenuItems
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: .fixture(name: "A"))
        orderController.addToOrder(item: .fixture(name: "B"))
        
        // Assert the order contains two value
        #expect(orderController.order.items.count == 2)
        
        // Act by calling the reset
        orderController.reset()
        
        // Assert the order is empty
        #expect(orderController.order.items.isEmpty)
    }
}
