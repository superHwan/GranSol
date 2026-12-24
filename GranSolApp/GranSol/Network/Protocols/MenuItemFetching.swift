//
//  MenuItemFetching.swift

protocol MenuItemFetching {
    func fetchDishOfTheDay() async throws -> MenuItem
}
