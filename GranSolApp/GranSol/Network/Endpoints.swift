//
//  Endpoints.swift

enum Endpoints {
    static let menu = Endpoint<[MenuItem]>(path: "menu_response")
    static let dishOfTheDay = Endpoint<MenuItem>(path: "dish_of_the_day")
    static let reserveStock = Endpoint<OrderReservationResponse>(path: "reserve_stock")
    static let confirmOrder = Endpoint<OrderReservationResponse>(path: "confirm_order")
    static let releaseStock = Endpoint<OrderReservationResponse>(path: "release_stock")
    static let banners = Endpoint<OrderReservationResponse>(path: "banners")
}
