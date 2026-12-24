//
//  MenuItemJSONTests.swift

@testable import GranSol
import Testing
import Foundation

class MenuItemJSONTests {
    @Test func `can decode from JSON (from Inline String)`() throws {
        // Arrange the JSON Data input
        let json = """
            {
                "id": "550e8400-e29b-41d4-a716-446655440000",
                "name": "a name",
                "category": "starter",
                "spicy": false,
                "price": 12.9,
                "stock": 100
            }
            """
        let data = try #require(json.data(using: .utf8))
        
        // Act by decoding a MenuItem instance from the data
        let item = try JSONDecoder().decode(MenuItem.self, from: data)
        
        // Assert the MenuItem matches the input
        #expect(item.name == "a name")
        #expect(item.category == .starter)
        #expect(item.spicy == false)
        #expect(item.price == 12.9)
        #expect(item.stock == 100)
    }
    
    @Test func `can decode from JSON (from file)`() throws {
        // Arrange the JSON Data input
        let url = try #require(
            Bundle(for: type(of: self))
                .url(forResource: "menu_item", withExtension: "json")
        )
        let data = try Data(contentsOf: url)
        
        // Act by decoding a MenuItem instance from the data
        let item = try JSONDecoder().decode(MenuItem.self, from: data)
        
        // Assert the MenuItem matches the input
        #expect(item.name == "a name")
        #expect(item.category == .soup)
        #expect(item.spicy == true)
        #expect(item.price == 1.0)
        #expect(item.stock == 100)
    }
    
    @Test func `can decode from JSON (from fixture)`() throws {
        // Arrange the input: JSON Data
        let json = MenuItem.jsonFixture(name: "new name")
        let data = try #require(json.data(using: .utf8))
        
        // Act by decoding a MenuItem instance from the data
        let item = try JSONDecoder().decode(MenuItem.self, from: data)
        
        // Assert the MenuItem matches the input
        #expect(item.name == "new name")
        #expect(item.category == .starter)
        #expect(item.spicy == false)
        #expect(item.price == 1.11)
        #expect(item.stock == 100)
    }
    
    @Test func `decoding an array of MenuItems`() throws {
        // Arrange the JSON Data input
        let json = """
            {
              "items": [
                {
                  "id": "550e8400-e29b-41d4-a716-446655440000",
                  "name": "nameA",
                  "category": "mainCourse",
                  "spicy": false,
                  "price": 9.0,
                  "stock": 100
                },
                {
                  "id": "550e8400-e29b-41d4-a716-446655480000",      
                  "name": "nameB",
                  "category": "dessert",
                  "spicy": true,
                  "price": 9.0,
                  "stock": 200
                }
              ]
            }
            """
        let data = try #require(json.data(using: .utf8))
        
        // Act by decoding a MenuItem instance from the data
        let items = try JSONDecoder().decode(MenuResponse.self, from: data).items
        
        // Assert the MenuItems match the input
        // Two MenuItems were decoded
        #expect(items.count == 2)
        
        // The first value
        let firstMenu = try #require(items[safe: 0])
        #expect(firstMenu.name == "nameA")
        #expect(firstMenu.category == .mainCourse)
        #expect(firstMenu.spicy == false)
        #expect(firstMenu.price == 9.0)
        #expect(firstMenu.stock == 100)
        
        // The second value
        let secondMenu = try #require(items[safe: 1])
        #expect(secondMenu.name == "nameB")
        #expect(secondMenu.category == .dessert)
        #expect(secondMenu.spicy == true)
        #expect(secondMenu.price == 9.0)
        #expect(secondMenu.stock == 200)
    }
    
    struct MenuResponse: Identifiable, Decodable {
        var id = UUID()
        let items: [MenuItem]
        
        enum CodingKeys: CodingKey {
            case items
        }
    }
}
