import Testing
@testable import GranSol

@MainActor
struct CheckoutItemsListViewModelTests {
    
    // MARK: item partitioning
    @Test func `when items are no more than two all are visible`() {
        // Arrange: input: OrderItems(2); instantiate the SUT
        let inputOrderItems = [
            OrderItem.fixture(),
            OrderItem.fixture()
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        #expect(viewModel.visibleItems.count == 2)
        #expect(viewModel.collapsibleItems.count == 0)
    }
    
    @Test func `when items are more than two only first two are visible, rest are folded`() {
        // Arrange: input: OrderItems(3); instantiate the SUT
        let inputOrderItems = [
            OrderItem.fixture(item: .fixture(name: "A")),
            OrderItem.fixture(item: .fixture(name: "B")),
            OrderItem.fixture(item: .fixture(name: "C")),
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        #expect(viewModel.visibleItems.count == 2)
        #expect(viewModel.visibleItems.first?.item.name == "A")
        #expect(viewModel.visibleItems.last?.item.name == "B")
        
        #expect(viewModel.collapsibleItems.count == 1)
        #expect(viewModel.collapsibleItems.first?.item.name == "C")
    }
    
    // MARK: toggle visibility
    @Test func `when items are no more than two does not show expand toggle`() {
        // Arrange: input: OrderItems(1); instantiate the SUT
        let inputOrderItems = [
            OrderItem.fixture()
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        // Assert: shouldShowExpandButton is false
        #expect(viewModel.shouldShowExpandButton == false)
    }
    @Test func `when items are more than two shows expand toggle`() {
        // Arrange: input: OrderItems(3)
        let inputOrderItems = [
            OrderItem.fixture(),
            OrderItem.fixture(),
            OrderItem.fixture()
        ]
        // Act: instantiate the SUT
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        // Assert: shouldShowExpandButton is true
        #expect(viewModel.shouldShowExpandButton)
    }
    
    // MARK: collapsible items count
    @Test func `when items are more than two text contains remaining count`() {
        // Arrange: input: OrderItems(1+2 visible, 1+3 collapsible)
        let expectedCount = 4
        let inputOrderItems = [
            OrderItem.fixture(quantity: 1),
            OrderItem.fixture(quantity: 2),
            OrderItem.fixture(quantity: 1),
            OrderItem.fixture(quantity: 3),
        ]
        // Act: instantiate the SUT
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        // Assert: contains two items
        #expect(viewModel.collapsibleItems.count == 2)
        // Assert: the sum of two items' quantity
        #expect(viewModel.collapsibleCount == expectedCount)
    }
    
    // MARK: toggle button text
    @Test func `when items are no more than two text is empty`() {
        // Arrange: input: OrderItems(2); instantiate the SUT
        let inputOrderItems = [
            OrderItem.fixture(),
            OrderItem.fixture()
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        // Assert
        #expect(viewModel.expandButtonText.isEmpty)
    }
    @Test func `when items are more than two and isExpanded false text is expand prompt`() {
        // Arrange: input: OrderItems(1+1 visible, 2+3 collapsible)
        let expectedButtonText = "展开更多（共5件）"
        let expectedButtonSFSymbolText = "chevron.down"
        let inputOrderItems = [
            OrderItem.fixture(quantity: 1),
            OrderItem.fixture(quantity: 1),
            OrderItem.fixture(quantity: 2),
            OrderItem.fixture(quantity: 3),
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        // Act: before presses the button
        
        // Assert
        #expect(viewModel.expandButtonText == expectedButtonText)
        #expect(viewModel.expanedButtonSFSymbolText == expectedButtonSFSymbolText)
    }
    @Test func `when items are more than two and isExpanded true text is collapse prompt`() {
        // Arrange: input: OrderItems(1+1 visible, 2+3 collapsible)
        let expectedButtonText = "点击收起"
        let expectedButtonSFSymbolText = "chevron.up"
        let inputOrderItems = [
            OrderItem.fixture(quantity: 1),
            OrderItem.fixture(quantity: 1),
            OrderItem.fixture(quantity: 2),
            OrderItem.fixture(quantity: 3),
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        // Act: presses the button
        viewModel.toggleExpanded()
        
        // Assert
        #expect(viewModel.expandButtonText == expectedButtonText)
        #expect(viewModel.expanedButtonSFSymbolText == expectedButtonSFSymbolText)
    }

    // MARK: toggle button action
    @Test func `when toggleExpanded is called flips isExpanded value`() {
        // Arrange input: OrderItems(3); instantiate the SUT
        let inputOrderItems = [
            OrderItem.fixture(),
            OrderItem.fixture(),
            OrderItem.fixture()
        ]
        let viewModel = CheckoutItemsList.ViewModel(items: inputOrderItems)
        
        #expect(viewModel.isExpanded == false)
        
        // Act: calling the method
        viewModel.toggleExpanded()
        
        #expect(viewModel.isExpanded)
    }
}
