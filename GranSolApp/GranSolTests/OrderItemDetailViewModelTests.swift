//
//  OrderItemDetailViewModelTests.swift

@testable import GranSol
import Testing

@MainActor
struct OrderItemDetailViewModelTests {
    // MARK: rendering
    @Test func `presenting order item data correctly`() throws {
        // Arrange inputs: MenuItem(q2), OrderController(added item), OrderItem
        let expectedName = "ham"
        let expectedQuantity = 2
        let expectedPrice = "¥20.0"
        let menuItem = MenuItem.fixture(name: expectedName, price: 10)
        let orderController = OrderController(orderStoring: OrderStoringFake())
        orderController.addToOrder(item: menuItem, quantity: expectedQuantity)
        
        let orderItem = try #require(orderController.order.items.first)
        
        // Act: instantiate the SUT
        let viewModel = OrderItemDetail.ViewModel(
            orderItem: orderItem,
            orderController: orderController
        )
        
        // Assert
        #expect(viewModel.menuName == expectedName)
        #expect(viewModel.priceText == expectedPrice)
        #expect(viewModel.quantity == expectedQuantity)
    }
    
    // MARK: button events
    @Test func `tapping plus button triggers adjust quantity`() throws {
        // Arrange inputs: MenuItem(q1), OrderController(added item), ViewModel
        let menuItem = MenuItem.fixture()
        let orderController = OrderController(orderStoring: OrderStoringFake())
        orderController.addToOrder(item: menuItem, quantity: 1)
        
        let orderItem = try #require(orderController.order.items.first)
        let viewModel = OrderItemDetail.ViewModel(
            orderItem: orderItem,
            orderController: orderController
        )
        #expect(viewModel.quantity == 1)
        
        // Act: tap plus button
        viewModel.increaseQuantity()
        
        #expect(viewModel.quantity == 2)
        
    }
    
    @Test func `tapping minus button triggers adjust quantity`() throws {
        // Arrange inputs: MenuItem(q2), OrderController(added item), ViewModel
        let menuItem = MenuItem.fixture()
        let orderController = OrderController(orderStoring: OrderStoringFake())
        orderController.addToOrder(item: menuItem, quantity: 2)
        
        let orderItem = try #require(orderController.order.items.first)
        let viewModel = OrderItemDetail.ViewModel(
            orderItem: orderItem,
            orderController: orderController
        )
        #expect(viewModel.quantity == 2)
        
        // Act: tap minus button
        viewModel.decreaseQuantity()
        
        #expect(viewModel.quantity == 1)
    }
}
