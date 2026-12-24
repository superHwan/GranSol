//
//  OrderItemSheetViewModelTests.swift

@testable import GranSol
import Testing

@MainActor
struct OrderItemSheetViewModelTests {
    @Test func `when order is empty shows zero`() {
        // Arrange expected + inputs: OrderController(empty); instantiate the SUT
        let expectedText = "已选购0件"
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let viewModel = OrderItemsSheet.ViewModel(orderController: orderController)
        
        // Act by reading the value + Assert
        #expect(viewModel.items.count == 0)
        #expect(viewModel.countText == expectedText)
    }
    
    @Test func `when order contains two items shows two`() {
        // Arrange expected + inputs: OrderController(added); instantiate the SUT
        let expectedText = "已选购2件"
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        orderController.addToOrder(item: .fixture())
        orderController.addToOrder(item: .fixture())
        
        let viewModel = OrderItemsSheet.ViewModel(orderController: orderController)
        
        // Act by reading the value + Assert
        #expect(viewModel.items.count == 2)
        #expect(viewModel.countText == expectedText)
    }
}
