//
//  MenuItemDetailViewModelTests.swift

@testable import GranSol
import Testing

@MainActor
struct MenuItemDetailViewModelTests {
    // MARK: plus button
    @Test func `increasing preview quantity to max`() {
        // Arrange: MenuItem, OrderController(empty)
        let item = MenuItem.fixture(stock: 2)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // Assert: the default preview quantity is 1
        #expect(viewModel.preQuantity == 1)
        
        // Act: tapping the plus button to add 1
        viewModel.increaseQuantity()
        
        // Assert: the item's preview quantity is 2
        #expect(viewModel.preQuantity == 2)
    }
    
    @Test func `trying to increase preview quantity over max stays at max`() {
        // Arrange: MenuItem(max: 2), OrderController(empty)
        let item = MenuItem.fixture(stock: 2)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // Assert: the default preview quantity is 1
        #expect(viewModel.preQuantity == 1)
        
        // Act: tapping the plus button to add 1
        viewModel.increaseQuantity()
        
        // Assert: the item's preview quantity is 2
        #expect(viewModel.preQuantity == 2)
        
        // Act: tapping the plus button to add 1
        viewModel.increaseQuantity()
        
        // Assert: the preview quantity still is 2
        #expect(viewModel.preQuantity == 2)
    }
    
    // MARK: minus button
    @Test func `reducing preview quantity to one`() {
        // Arrange: MenuItem(3), OrderController(empty)
        let item = MenuItem.fixture()
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // add to 2
        viewModel.increaseQuantity()
        
        // Assert: the item's preview quantity is 2
        #expect(viewModel.preQuantity == 2)
        
        // Act: tapping the minus button to minus 1
        viewModel.decreaseQuantity()
        // Assert: the item's preview quantity is 1
        #expect(viewModel.preQuantity == 1)
    }
    
    @Test func `trying to reduce preview quantity below one keeps it at one`() {
        // Arrange: MenuItem(3), OrderController(empty)
        let item = MenuItem.fixture()
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // add to 2
        viewModel.increaseQuantity()
        
        // Assert: the item's preview quantity is 2
        #expect(viewModel.preQuantity == 2)
        
        // Act: tapping the minus button to minus 1
        viewModel.decreaseQuantity()
        // Assert: the preview quantity is 1
        #expect(viewModel.preQuantity == 1)
        
        // Act: tapping the minus button to minus 1
        viewModel.decreaseQuantity()
        // Assert: the preview quantity still is 1
        #expect(viewModel.preQuantity == 1)
    }
    
    // MARK: confirm button
    @Test func `adding menu item with preview quantity 3 to order`() {
        // Arrange: MenuItem(3), OrderController(empty)
        let item = MenuItem.fixture()
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // Assert: the default preview quantity is 1
        #expect(viewModel.preQuantity == 1)
        
        // Act: tapping the plus button to add 2
        viewModel.increaseQuantity()
        viewModel.increaseQuantity()
        
        // Assert: the preview quantity is 3
        #expect(viewModel.preQuantity == 3)
        
        // Act: tapping the confirming button
        viewModel.addItemToOrder()
        
        // Assert: only one item was added
        #expect(orderController.order.items.count == 1)
        // Assert: the added item's quantity is 3
        #expect(orderController.order.items.first?.quantity == 3)
    }
    
    // MARK: total price of an item
    @Test func `preview quantity of 2 with unit price 9.9 formats total price correctly`() {
        // Arrange: MenuItem, OrderController(empty)
        let expectedTotalPrice = 19.8
        let expectedTotalPriceText = "¥19.8"
        let item = MenuItem.fixture(price: 9.9)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // Act: tapping the plus button to add 1
        viewModel.increaseQuantity()
        
        // Assert: the preview quantity is 2
        #expect(viewModel.preQuantity == 2)
        // Assert: the total price is the expected one
        #expect(viewModel.previewTotalPrice == expectedTotalPrice)
        // Assert: the string of the total price
        #expect(viewModel.previewTotalPriceText == expectedTotalPriceText)
    }
    
    @Test func `hitting max quantity keeps preview total price unchanged`() {
        // Arrange: MenuItem(max2), OrderController(empty)
        let expectedTotalPrice = 20.0
        let expectedTotalPriceText = "¥20.0"
        let item = MenuItem.fixture(price: 10, stock: 2)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // Act: add 1
        viewModel.increaseQuantity()
        // Assert: the preview quantity is 2
        #expect(viewModel.preQuantity == 2)
        
        // Act: try to add 1 but fail
        viewModel.increaseQuantity()
        
        // Assert: the preview quantity is 2
        #expect(viewModel.preQuantity == 2)
        // Assert: the total price is the expected one
        #expect(viewModel.previewTotalPrice == expectedTotalPrice)
        // Assert: the string of the total price
        #expect(viewModel.previewTotalPriceText == expectedTotalPriceText)
    }
    
    @Test func `attempting to decrease below 1 keeps preview total price unchanged`() {
        // Arrange: MenuItem, OrderController(empty)
        let expectedTotalPrice = 10.0
        let expectedTotalPriceText = "¥10.0"
        let item = MenuItem.fixture(price: 10)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = MenuItemDetail.ViewModel(item: item, orderController: orderController)
        
        // Assert: the preview quantity is 1
        #expect(viewModel.preQuantity == 1)
        
        // Act: minus 1
        viewModel.decreaseQuantity()
        // Assert: the preview quantity is 1
        #expect(viewModel.preQuantity == 1)
        // Assert: the total price is the expected one
        #expect(viewModel.previewTotalPrice == expectedTotalPrice)
        // Assert: the string of the total price
        #expect(viewModel.previewTotalPriceText == expectedTotalPriceText)
    }
}
