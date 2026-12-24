//
//  OrderButtonViewModelTests.swift

@testable import GranSol
import Testing

@MainActor
struct OrderButtonViewModelTests {
    //MARK: order button's showing
    @Test func `when no item in order does not show order button`() {
        // Arrange inputs: OrderController(empty); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let viewModel = OrderButton.ViewModel(
            orderController: orderController
        )
        
        // Act + Assert: read the property and equal false
        #expect(viewModel.showingOrderButton == false)
    }
    
    @Test func `when item in order shows order button`() {
        // Arrange inputs: OrderController(added item); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: MenuItem.fixture())
        let viewModel = OrderButton.ViewModel(
            orderController: orderController
        )
        
        // Act + Assert: read the property and equal false
        #expect(viewModel.showingOrderButton)
    }
    
    // MARK: price button text - price
    @Test func `when order is empty does not expose total`() {
        // Arrange inputs: OrderController(added item); instantiate the SUT
        let expectedPrice = "¥0.0"
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let viewModel = OrderButton.ViewModel(
            orderController: orderController
        )
        
        // Act by reading the total price value + Assert
        #expect(viewModel.priceText == expectedPrice)
    }
    
    @Test func `when order is not empty expose total`() {
        // Arrange inputs: OrderController(added item); instantiate the SUT
        let expectedPrice = "¥11.9"
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: MenuItem.fixture(price: 10.1))
        orderController.addToOrder(item: MenuItem.fixture(price: 1.8))
        
        let viewModel = OrderButton.ViewModel(
            orderController: orderController
        )
        
        // Act by reading the total price value + Assert
        #expect(viewModel.priceText == expectedPrice)
    }
    
    // MARK: price button action - show sheet
    @Test func `toggles presentation of the order item sheet`() {
        // Arrange inputs: OrderController(empty); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = OrderButton.ViewModel(
            orderController: orderController
        )
        
        // Assert: before tapping, it is false
        #expect(viewModel.showingOrderItems == false)
        
        // Act by tapping
        viewModel.toggleOrderItemsSheet()
        
        // Assert: after tapping
        #expect(viewModel.showingOrderItems == true)
    }
}
