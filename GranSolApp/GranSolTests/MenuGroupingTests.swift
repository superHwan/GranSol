//
//  MenuGroupingTests.swift

import Testing
@testable import GranSol

struct MenuGroupingTests {
    // 无菜肴，来源于零个类别（最先实现）
    @Test func `with empty category gives empty sections`() {
        // Arrange the input: an empty menu
        let menu: [MenuItem] = []
        
        // Act on the SUT to get the output: the sections array
        let sections = groupMenuByCategory(menu)
        
        // Assert the sections array is empty
        #expect(sections.isEmpty)
    }
    
    // 单个菜肴，来源于单个类别（第二实现）
    @Test func `with one category gives one section`() throws {
        // Arrange the input: an one category menu
        let menu: [MenuItem] = [
            MenuItem.fixture(category: .mainCourse, name: "lasagna with meat sauce"),
            MenuItem.fixture(category: .mainCourse, name: "ziti chicken alfredo"),
            MenuItem.fixture(category: .mainCourse, name: "cheese ravioli"),
        ]
        
        // Act on the SUT to get the output: the sections array
        let sections = groupMenuByCategory(menu)
        
        // Assert the sections array count is one
        #expect(sections.count == 1)
        // Assert the Second section holds all the elements from the menu
        let section = try #require(sections.first)
        let items = section.items
        #expect(items.count == 3)
        #expect(items.first?.name == "lasagna with meat sauce")
        #expect(items.last?.name == "cheese ravioli")
    }
    
    // 多个菜肴，每个菜肴来源于不同类别
    @Test func `with many categories gives one section each`() {
        // Arrange the input: multi-category menus
        let menu = [
            MenuItem.fixture(category: .mainCourse, name: "a pasta"),
            MenuItem.fixture(category: .drink, name: "a drink"),
            MenuItem.fixture(category: .mainCourse, name: "another pasta"),
            MenuItem.fixture(category: .dessert, name: "a dessert")
        ]
        
        // Act on the SUT to get the output: the sections array
        let sections = groupMenuByCategory(menu)
        
        // Assert the sections array count is three
        #expect(sections.count == 3)
        // Assert three sections hold a different category each
        #expect(sections[safe: 0]?.category == .dessert)
        #expect(sections[safe: 1]?.category == .drink)
        #expect(sections[safe: 2]?.category == .mainCourse)
    }
    
    // 多个类别，按字母表顺序排列
    @Test func `sorts by category in forward alphabetical order`() {
        // Arrange the input: multi-category menus
        let menu = [
            MenuItem.fixture(category: .mainCourse, name: "a pasta"),
            MenuItem.fixture(category: .drink, name: "a drink"),
            MenuItem.fixture(category: .mainCourse, name: "another pasta"),
            MenuItem.fixture(category: .dessert, name: "a dessert")
        ]
        
        // Act on the SUT to get the output: the sections array
        let sections = groupMenuByCategory(menu)
        
        // Assert the sections array count is three
        #expect(sections.count == 3)
        // Assert three sections are sorted by category in forward alphabetical order
        #expect(sections[safe: 0]?.category == .dessert)
        #expect(sections[safe: 1]?.category == .drink)
        #expect(sections[safe: 2]?.category == .mainCourse)
    }
}
