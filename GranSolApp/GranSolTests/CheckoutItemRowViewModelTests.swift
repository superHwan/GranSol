import Testing
@testable import GranSol

struct CheckoutItemRowViewModelTests {
    @Test func `the value comes from the inputing item`() {
        let expectedName = "ham"
        let expectedPrice = "¥9.9"
        let expectedItemCount = "×2"
        
        let inputOrderItem = OrderItem(item: MenuItem.fixture(name: "ham", price: 9.9), quantity: 2)
        
        let viewModel = CheckoutItemRow.ViewModel(orderItem: inputOrderItem)
        
        #expect(expectedName == viewModel.name)
        #expect(expectedPrice == viewModel.price)
        #expect(expectedItemCount == viewModel.itemCount)
    }
}
