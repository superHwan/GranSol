//
//  MenuCategory.swift

enum MenuCategory: String, CaseIterable {
    case starter
    case mainCourse
    case soup
    case drink
    case dessert
    
    var displayName: String {
        switch self {
        case .starter: "前菜"
        case .mainCourse: "主菜"
        case .soup: "汤"
        case .drink: "饮品"
        case .dessert: "甜品"
        }
    }
}

extension MenuCategory: Codable {}
