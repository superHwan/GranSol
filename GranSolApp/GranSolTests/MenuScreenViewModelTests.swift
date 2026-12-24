//
//  MenuScreenViewModelTests.swift
@testable import GranSol
import Testing
import RemoteData

@MainActor
struct MenuScreenViewModelTests {
    
    @Test func `when menuItem id exists returns matching menu item`() async throws {
        // Arrange: fetching(dummy); MenuItem-BannerDestination, set sections to .success
        let viewModel = MenuScreen.ViewModel(fetcher: MBIFetchingDummy())
        
        let expectedItem = MenuItem.fixture(name: "A")
        let expectedSections: [MenuSection] = [
            .fixture(items: [expectedItem])
        ]
        viewModel.menuListVM.setSectionsForTesting(.success(expectedSections))
        
        // Act by calling the resolveDestination
        let destination = BannerDestination.menuItem(id: expectedItem.id)
        let resolvedItem = viewModel.resolveDestination(destination)
        
        // Assert
        let item = try #require(resolvedItem)
        #expect(item == expectedItem)
    }
    
    @Test func `when menuItem id does not exist returns nil`() async throws {
        // Arrange: fetching(dummy); MenuItem-BannerDestination, set sections to .success
        let viewModel = MenuScreen.ViewModel(fetcher: MBIFetchingDummy())
        
        let existingItem = MenuItem.fixture(name: "A")
        let notExistingItem = MenuItem.fixture(name: "B")
        let expectedSections: [MenuSection] = [
            .fixture(items: [existingItem])
        ]
        viewModel.menuListVM.setSectionsForTesting(.success(expectedSections))
        
        // Act by calling the resolveDestination
        let destination = BannerDestination.menuItem(id: notExistingItem.id)
        let resolvedItem = viewModel.resolveDestination(destination)
        
        // Assert
        #expect(resolvedItem == nil)
    }
    
    @Test func `when run before loading menu sections are loaded returns nil`() async throws {
        // Arrange: fetching(dummy); MenuItem-BannerDestination, set sections to .notAsked(default)
        let viewModel = MenuScreen.ViewModel(fetcher: MBIFetchingDummy())
        
        let existingItem = MenuItem.fixture(name: "A")
        
        // Assert: sections is .notAsked
        guard case .notAsked = viewModel.menuListVM.sections else {
            Issue.record("Expected .notAsked, got \(viewModel.menuListVM.sections)")
            return
        }
        
        // Act by calling the resolveDestination
        let destination = BannerDestination.menuItem(id: existingItem.id)
        let resolvedItem = viewModel.resolveDestination(destination)
        
        // Assert
        #expect(resolvedItem == nil)
    }
}
