//
//  MenuSection+Fixture.swift

@testable import GranSol

extension MenuSection {
    static func fixture(
        category: MenuCategory = .starter,
        items: [MenuItem] = [.fixture()]
    ) -> MenuSection {
        MenuSection(
            category: category,
            items: items
        )
    }
}
