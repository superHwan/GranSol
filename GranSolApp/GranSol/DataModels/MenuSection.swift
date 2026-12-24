//
//  MenuSection.swift

struct MenuSection {
    let category: MenuCategory
    let items: [MenuItem]
}

extension MenuSection: Identifiable {
    var id: String { category.displayName }
}
 extension MenuSection: Equatable {
    static func == (lhs: MenuSection, rhs: MenuSection) -> Bool {
        return lhs.category.rawValue == rhs.category.rawValue
    }
}

extension MenuSection: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
