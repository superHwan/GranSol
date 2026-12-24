@testable import GranSolVprServer
import VaporTesting
import Testing

struct MenuStoreTests {
    // MARK: reserveStock
    @Test func `when available stock enough, reserve stock succeeds and does not modify menu stock`() async throws {
        // Arrange: stock(3), order(2), submit
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let store = MenuStore(menu: [ham])
        
        let orderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 2, name: ham.name)
        ])
        
        // Act: reserve stock
        let orderReservationResponse = await store.reserveStock(for: orderSubmission)
        
        // Assert: reserve succeeds
        #expect(orderReservationResponse.isSuccess)
        #expect(orderReservationResponse.reservationID != nil)
        
        // Assert: only one reservation was added +  new reservation contains one item
        let reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 1)
        let reservation = try #require(reservations.first)
        #expect(reservation.items.count == 1)
        
        // Assert: the quantity of the menu item in the reservation is 2
        let menuItem = try #require(reservation.items.first)
        #expect(menuItem.quantity == 2)
        
        // Assert: menu stock still is 3 (not deduct before payment is successful‌)
        let menu = await store.getAll()
        #expect(menu.first?.stock == 3)
    }
    
    @Test func `when available stock not enough, reserve stock fails and does not modify menu stock`() async throws {
        // Arrange: stock(3), order(4)
        let expectedName = "ham"
        let expectedStock = 3
        let ham = MenuItem.fixture(name: expectedName, stock: expectedStock)
        let store = MenuStore(menu: [ham])
        
        let orderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 4, name: ham.name)
        ])
        
        // Act: reserve stock
        let orderReservationResponse = await store.reserveStock(for: orderSubmission)
        
        // Assert: reserve fails (reservationID is nil, insufficientItems is not empty)
        #expect(orderReservationResponse.isSuccess == false)
        #expect(orderReservationResponse.reservationID == nil)
        #expect(orderReservationResponse.insufficientItems.count == 1)
        let insufficientItem = try #require(orderReservationResponse.insufficientItems.first)
        #expect(insufficientItem.name == expectedName)
        #expect(insufficientItem.availableStock == expectedStock)
        #expect(insufficientItem.menuItemId == ham.id)
        
        // Assert: reservation is empty
        let reservations = await store.getReservationsSnapshot()
        #expect(reservations.isEmpty)
        // Assert: menu stock still is 3 (not deduct)
        let menu = await store.getAll()
        #expect(menu.first?.stock == 3)
    }
    
    // MARK: confirmOrder
    @Test func `when reservationID is valid, confirm order succeeds and deducts menu stock`() async throws {
        // Arrange: stock(3, 4), order(3, 3), reserve order(success)
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let egg = MenuItem.fixture(name: "egg", stock: 4)
        let store = MenuStore(menu: [ham, egg])
        
        let orderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 3, name: ham.name),
            OrderSubmissionItem(menuItemID: egg.id, quantity: 3, name: egg.name)
        ])
        
        let orderReservationResponse = await store.reserveStock(for: orderSubmission)
        
        #expect(orderReservationResponse.isSuccess)
        let reservationID = try #require(orderReservationResponse.reservationID) // 客户端接收到的id，会再次返回给服务端
        // only one reservation
        var reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 1)
        // menu items stock is (3, 4) (ascending - added time)
        var menu = await store.getAll()
        #expect(menu.first?.stock == 3)
        #expect(menu.last?.stock == 4)
        
        // Act: confirm order (deduct stock)
        let confirmationResponse = await store.confirmOrder(reservationID: reservationID)
        
        // Assert: confirm succeeds (success + message == "订单提交成功。")
        #expect(confirmationResponse.isSuccess)
        #expect(confirmationResponse.message == "订单提交成功。")
        // Assert: reservations is empty
        reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 0)
        // Assert: menu stock is (0, 1)
        menu = await store.getAll()
        #expect(menu.first?.stock == 0)
        #expect(menu.last?.stock == 1)
    }
    
    @Test func `when reservationID does not exist, confirm order fails`() async throws {
        // Arrange: fake id; existing id (OrderSubmission + reserve order)
        let store = MenuStore(menu: [])
        
        let nonExistingID = UUID()
        
        // Act: confirm order
        let confirmationResponse = await store.confirmOrder(reservationID: nonExistingID)
        
        // Assert: confirm fails (fail + message == "订单丢失，请联系现场服务人员。")
        #expect(confirmationResponse.isSuccess == false)
        #expect(confirmationResponse.message == "订单丢失，请联系现场服务人员。")
    }
    
    @Test func `when reservationID is expired, confirm order fails`() async throws {
        // Arrange: submission, reserve order(success); DateProviding(stub)
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let dateProvidingStub = DateProvidingStub(startDate: Date.now)
        let store = MenuStore(
            menu: [ham],
            dateProviding: dateProvidingStub
        )
        
        let hamOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 3, name: ham.name)
        ])
        
        let orderReservationResponse = await store.reserveStock(for: hamOrderSubmission)
        #expect(orderReservationResponse.isSuccess)
        let reservationID = try #require(orderReservationResponse.reservationID) // 客户端接收到的id，会再次返回给服务端
        
        // timeout
        dateProvidingStub.advance(by: 15 * 60)
        
        // Act: confirm order
        let confirmationResponse = await store.confirmOrder(reservationID: reservationID)
        
        // Assert: reservation is empty (cleaned)
        let reservations = await store.getReservationsSnapshot()
        #expect(reservations.isEmpty)
        
        // Assert: confirm fails (fail + message == "订单丢失，请联系现场服务人员。")
        #expect(confirmationResponse.isSuccess == false)
        #expect(confirmationResponse.message == "订单丢失，请联系现场服务人员。")
        
        // Assert: menu stock is 3
        let items = await store.getAll()
        #expect(items.first?.stock == 3)
    }
    
    // MARK: releaseStock
    @Test func `when reservationID is valid, release stock succeeds`() async throws {
        // Arrange: stock(3, 4), order(3, 3), reserve order(success)
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let egg = MenuItem.fixture(name: "egg", stock: 4)
        let store = MenuStore(menu: [ham, egg])
        
        let orderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 3, name: ham.name),
            OrderSubmissionItem(menuItemID: egg.id, quantity: 3, name: egg.name)
        ])
        
        let orderReservationResponse = await store.reserveStock(for: orderSubmission)
        
        #expect(orderReservationResponse.isSuccess)
        let reservationID = try #require(orderReservationResponse.reservationID) // 客户端接收到的id，会再次返回给服务端
        // only one reservation
        var reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 1)
        // menu items stock is (3, 4) (ascending - added time)
        var menu = await store.getAll()
        #expect(menu.first?.stock == 3)
        #expect(menu.last?.stock == 4)
        
        // Act: release stock
        let releaseResponse = await store.releaseStock(reservationID: reservationID)
        
        // Assert: release succeeds (success + message == "订单提交成功。")
        #expect(releaseResponse.isSuccess)
        // Assert: reservations is empty
        reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 0)
        // Assert: menu stock is (3,4)
        menu = await store.getAll()
        #expect(menu.first?.stock == 3)
        #expect(menu.last?.stock == 4)
    }
    
    @Test func `when reservationID does not exist or expired, release stock fails`() {}
    
    @Test func `when reservationID does not exist, release stock fails`() async throws {
        // Arrange: fake id; existing id (OrderSubmission + reserve order)
        let store = MenuStore(menu: [])
        
        let nonExistingID = UUID()
        
        // Act: release order
        let releaseResponse = await store.releaseStock(reservationID: nonExistingID)
        
        // Assert: release fails
        #expect(releaseResponse.isSuccess == false)
    }
    
    @Test func `when reservationID is expired, release stock fails`() async throws {
        // Arrange: submission, reserve order(success); DateProviding(stub)
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let dateProvidingStub = DateProvidingStub(startDate: Date.now)
        let store = MenuStore(
            menu: [ham],
            dateProviding: dateProvidingStub
        )
        
        let hamOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 3, name: ham.name)
        ])
        
        let orderReservationResponse = await store.reserveStock(for: hamOrderSubmission)
        #expect(orderReservationResponse.isSuccess)
        let reservationID = try #require(orderReservationResponse.reservationID) // 客户端接收到的id，会再次返回给服务端
        
        // timeout
        dateProvidingStub.advance(by: 15 * 60)
        
        // Act: release order
        let releaseResponse = await store.releaseStock(reservationID: reservationID)
        
        // Assert: reservation is empty (cleaned)
        let reservations = await store.getReservationsSnapshot()
        #expect(reservations.isEmpty)
        
        // Assert: release fails
        #expect(releaseResponse.isSuccess == false)
        
        // Assert: menu stock is 3
        let items = await store.getAll()
        #expect(items.first?.stock == 3)
    }
    
    // MARK: cleanupExpiredReservation
    @Test func `removes reservations whose expiresAt is earlier than now`() async throws {
        // Arrange: hamSubmission(before 15 min), eggSubmission(after 15min), reserve order(success); DateProviding(stub); expires in 15 minutes
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let egg = MenuItem.fixture(name: "egg", stock: 3)
        let dateProvidingStub = DateProvidingStub(startDate: Date.now)
        let store = MenuStore(
            menu: [ham, egg],
            dateProviding: dateProvidingStub,
            reservationTTL: 15 * 60
        )
        
        let hamOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 3, name: ham.name)
        ])
        let eggOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: egg.id, quantity: 3, name: egg.name)
        ])
        
        let hamReservationResponse = await store.reserveStock(for: hamOrderSubmission)
        #expect(hamReservationResponse.isSuccess)
        
        var reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 1)
        
        // after 15 min
        dateProvidingStub.advance(by: 15 * 60)
        
        // Act: calling reserveStock(for:), which internally executes cleanupExpiredReservation()
        let eggReservationResponse = await store.reserveStock(for: eggOrderSubmission)
        
        // Assert: only one reservation
        reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 1)
    }
    
    @Test func `keeps reservations whose expiresAt is later than now`() async throws {
        // Arrange: hamSubmission(before 14 min), eggSubmission(after 14 min), reserve order(success); DateProviding(stub); expires in 15 minutes
        let ham = MenuItem.fixture(name: "ham", stock: 3)
        let egg = MenuItem.fixture(name: "egg", stock: 3)
        let dateProvidingStub = DateProvidingStub(startDate: Date.now)
        let store = MenuStore(
            menu: [ham, egg],
            dateProviding: dateProvidingStub,
            reservationTTL: 15 * 60
        )
        
        let hamOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: ham.id, quantity: 3, name: ham.name)
        ])
        let eggOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: egg.id, quantity: 3, name: egg.name)
        ])
        
        let hamReservationResponse = await store.reserveStock(for: hamOrderSubmission)
        #expect(hamReservationResponse.isSuccess)
        
        var reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 1)
        
        // after 14 min
        dateProvidingStub.advance(by: 14 * 60)
        
        // Act: calling reserveStock(for:), which internally executes cleanupExpiredReservation()
        let eggReservationResponse = await store.reserveStock(for: eggOrderSubmission)
        #expect(eggReservationResponse.isSuccess)
        
        // Assert: still have one reservation
        reservations = await store.getReservationsSnapshot()
        #expect(reservations.count == 2)
    }
    
    // MARK: insertReservation
    @Test func `insert reservation appends to end when new expiresAt is latest`() {}
    @Test func `insert reservation inserts at head when new expiresAt is earliest`() {}
    @Test func `insert reservation inserts into middle for intermediate expiresAt`() {}
    
    // MARK: getReservedQuantity
    @Test func `sums quantity when contains matching active reservation`() {}
    @Test func `returns zero when no matching active reservation`() {}
}
