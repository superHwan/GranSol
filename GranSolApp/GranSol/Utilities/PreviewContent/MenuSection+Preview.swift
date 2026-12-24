//
//  MenuSection+Preview.swift
import Foundation

extension MenuSection {
    @MainActor
    static var previewSections: [MenuSection] = [
        MenuSection(category: .starter, items: [
            MenuItem(id: UUID(), category: .starter, name: "伊比利亚火腿配蜜瓜", spicy: false, price: 68, stock: 50),
            MenuItem(id: UUID(), category: .starter, name: "西班牙土豆煎蛋饼", spicy: false, price: 42, stock: 50),
            MenuItem(id: UUID(), category: .starter, name: "蒜香橄榄油虾仁", spicy: true, price: 56, stock: 50)
        ]),
        MenuSection(category: .soup, items: [
            MenuItem(id: UUID(), category: .soup, name: "冷番茄汤（安达卢西亚）", spicy: false, price: 36, stock: 100)
        ]),
        MenuSection(category: .mainCourse, items: [
            MenuItem(id: UUID(), category: .mainCourse, name: "海鲜烩饭", spicy: false, price: 98, stock: 50),
            MenuItem(id: UUID(), category: .mainCourse, name: "马德里炖牛尾", spicy: true, price: 88, stock: 50),
            MenuItem(id: UUID(), category: .mainCourse, name: "巴斯克烤鳕鱼", spicy: false, price: 92, stock: 50)
        ]),
        MenuSection(category: .drink, items: [
            MenuItem(id: UUID(), category: .drink, name: "桑格利亚果酒", spicy: false, price: 48, stock: 200),
            MenuItem(id: UUID(), category: .drink, name: "西班牙热巧克力", spicy: false, price: 32, stock: 200)
        ]),
        MenuSection(category: .dessert, items: [
            MenuItem(id: UUID(), category: .dessert, name: "巴斯克芝士蛋糕", spicy: false, price: 38, stock: 100),
            MenuItem(id: UUID(), category: .dessert, name: "焦糖布丁", spicy: false, price: 30, stock: 100)
        ])
    ]
}
