//
//  MenuItem+Preview.swift
import Foundation

extension MenuItem {
    static var previewSampleStarter: MenuItem {
        MenuItem(id: UUID(), category: .starter, name: "starter", spicy: false, price: 9.99, stock: 50)
    }
    
    static var previewSampleMain: MenuItem {
        MenuItem(id: UUID(), category: .mainCourse, name: "main course", spicy: true, price: 39.99, stock: 1000)
    }
    
    static var previewStockFive: MenuItem {
        MenuItem(id: UUID(), category: .mainCourse, name: "main course", spicy: true, price: 39.99, stock: 5)
    }
    
    static var previewStockIntMax: MenuItem {
        MenuItem(id: UUID(), category: .mainCourse, name: "main course", spicy: true, price: 39.99, stock: Int.max)
    }
}
