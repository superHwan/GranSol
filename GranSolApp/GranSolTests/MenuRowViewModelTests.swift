//
//  MenuRowViewModelTests.swift

import Testing
@testable import GranSol

@MainActor
struct MenuRowViewModelTests {
    @Test func `the name and price come from the given item`() {
        // Arrange the input: MenuItem
        let expectedName = "A"
        let expectedPrice = "¥10.0"
        let item = MenuItem.fixture(name: "A", price: 10)
        
        // Act on the SUT
        let viewModel = MenuRow.ViewModel(item: item)
        
        // Assert the name and price
        #expect(viewModel.name == expectedName)
        #expect(viewModel.price == expectedPrice)
    }
    
    @Test func `when item is not spicy text is none`() {
        // Arrange the input: not spicy item
        let item = MenuItem.fixture(name: "normal", spicy: false)
        
        // Act on the SUT to get the output: the ViewModel object that it reads the not spicy item's name
        let viewModel = MenuRow.ViewModel(item: item)
        
        // Assert when item is not spicy text is nil
        #expect(viewModel.spicy == nil)
    }
    
    @Test func `when item is spicy text contains spicy message`() {
        // Arrange the input: spicy item
        let item = MenuItem.fixture(name: "spicy", spicy: true)
        
        // Act on the SUT to get the output: the ViewModel object that it reads the spicy item's name
        let viewModel = MenuRow.ViewModel(item: item)
        
        // Assert when item is spicy text contains spicy message
        #expect(viewModel.spicy == "辣")
    }
}
