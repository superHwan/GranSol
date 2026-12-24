//
//  APIClientTests.swift

@testable import GranSol
import Testing
import Foundation

struct APIClientTests {
    // MARK: MenuFetching
    @Test func `when fetchMenu succeeds returns MenuItems`() async throws {
        // Arrange the inputs: json data, NetworkFetching(stub(success)); instantiate the SUT (APIClient)
        let json = """
            [
              {"id":"550e8400-e29b-41d4-a716-446655440000", "name": "n1", "category": "starter", "spicy": true, "price": 1.0, "stock": 10},
              {"id":"550e8400-e29b-41d4-a716-486655440000", "name": "n2", "category": "dessert", "spicy": false, "price": 2.0, "stock": 10},
            ]
            """
        let data = try #require(json.data(using: .utf8))
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .success(data)
        )
        
        let apiClient = APIClient(
            networkFetching: networkFetchingStub
        )
        
        // Act by calling the fetchMenu
        let menu = try await apiClient.fetchMenu()
        
        // Assert
        // Two events was received
        #expect(menu.count == 2)
        // the first one
        #expect(menu.first?.name == "n1")
        // the second one
        #expect(menu.last?.name == "n2")
    }
    
    // MARK: MenuItemFetching
    @Test func `when fetchDishOfTheDay succeeds returns MenuItem`() async throws {
        // Arrange the inputs: json data, NetworkFetching(stub(success)); instantiate the SUT (APIClient)
        let json = """
            {"id":"550e8400-e29b-41d4-a716-446655440000", "name": "n3", "category": "mainCourse", "spicy": true, "price": 3.0, "stock": 10}
            """
        let data = try #require(json.data(using: .utf8))
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .success(data)
        )
        
        let apiClient = APIClient(
            networkFetching: networkFetchingStub
        )
        
        // Act by calling the fetchDishOfTheDay to decode the MenuItem instance from the data
        let menuItem = try await apiClient.fetchDishOfTheDay()
        
        // Assert the MenuItem matches the input
        #expect(menuItem.name == "n3")
        #expect(menuItem.category == .mainCourse)
        #expect(menuItem.spicy == true)
        #expect(menuItem.price == 3.0)
    }
    
    @Test func `when request fails throws received error`() async {
        // Arrange the inputs: TestError, NetworkFetching(stub(failure)); instantiate the SUT (APIClient)
        let expectedError = TestError(id: 1)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .failure(expectedError)
        )
        
        let apiClient = APIClient(
            networkFetching: networkFetchingStub
        )
        
        // Act: calling the fetchMenu
        // Assert the error type is the given one
        await #expect(throws: expectedError) {
            try await apiClient.fetchMenu()
        }
        
        // Act: calling the fetchMenu + Assert
        await #expect(throws: expectedError) {
            try await apiClient.fetchDishOfTheDay()
        }
    }
    
    // MARK: URL component
    @Test func `use given base URL in request`() async throws {
        // Arrange the inputs: url(string), NetworkFetching(spy); instantiate the SUT (MenuFetcher)
        let expectedURLString = "http://localhost:8080/gransol/menu_response.json"
        
        let networkFetchingSpy = NetworkFetchingSpy()
        
        let apiClient = APIClient(
            networkFetching: networkFetchingSpy
        )
        
        // Act by calling the fetchMenu
        // Assert the url of the request is the given one
        await #expect(throws: URLError.self) {
            _ = try await apiClient.fetchMenu()
            
            #expect(networkFetchingSpy.receivedRequest?.url?.absoluteString == expectedURLString)
        }
    }
    
    // MARK: StockReserving
    @Test func `when reserve stock succeeds returns sufficient stock response`() async throws {
        // Arrange: NetworkFetching(spystub(success)); instantiate the SUT (APIClient); OrderSubmission; OrderReservationResponse
        let inputOrderSubmission = OrderSubmission(items: [OrderSubmissionItem.fixture()])
        let expectedOrderReservationResponse = OrderReservationResponse.fixture(isSuccess: true, insufficientItems: [])
        let responseData = try JSONEncoder().encode(expectedOrderReservationResponse)
        
        let networkFetchingSpyStub = NetworkFetchingSpyStub(
            result: .success(responseData)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingSpyStub)
        
        // Act: outgoing request body matches submission
        let response = try await apiClient.reserveStock(inputOrderSubmission)
        
        // Assert the request used the given submission
        let request = try #require(networkFetchingSpyStub.receivedRequest)
        let receivedData = try #require(request.httpBody)
        let receivedSubmission = try JSONDecoder().decode(OrderSubmission.self, from: receivedData)
        #expect(receivedSubmission == inputOrderSubmission)
        
        // Assert: decoded response matches expected sufficient-stock result
        #expect(response == expectedOrderReservationResponse)
    }
    
    @Test func `when reserve stock fails returns insufficient stock response`() async throws {
        // Arrange: NetworkFetching(spystub(success)); instantiate the SUT (APIClient); OrderSubmission; OrderReservationResponse
        let item = MenuItem.fixture()
        let inputOrderSubmission = OrderSubmission(items: [OrderSubmissionItem.fixture(menuItemID: item.id)])
        let expectedInsufficientItems = [InsufficientStockItem.fixture(menuItemId: item.id)]
        let expectedOrderReservationResponse = OrderReservationResponse.fixture(
            isSuccess: false,
            insufficientItems: expectedInsufficientItems
        )
        let responseData = try JSONEncoder().encode(expectedOrderReservationResponse)
        
        let networkFetchingSpyStub = NetworkFetchingSpyStub(
            result: .success(responseData)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingSpyStub)
        
        // Act by calling the reserveStock
        let response = try await apiClient.reserveStock(inputOrderSubmission)
        
        // Assert: outgoing request body matches submission
        let request = try #require(networkFetchingSpyStub.receivedRequest)
        let receivedData = try #require(request.httpBody)
        let receivedSubmission = try JSONDecoder().decode(OrderSubmission.self, from: receivedData)
        #expect(receivedSubmission == inputOrderSubmission)
        
        // Assert: decoded response matches expected insufficient-stock result
        #expect(response == expectedOrderReservationResponse)
    }
    
    @Test func `when reserve stock encounters error throws received error`() async throws {
        // Arrange: NetworkFetching(stub(failure)); instantiate the SUT (APIClient);
        let submission = OrderSubmission(items: [OrderSubmissionItem.fixture()])
        let networkError = URLError(.networkConnectionLost)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .failure(networkError)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingStub)
        
        // Act + Assert
        await #expect(throws: URLError.self) {
            try await apiClient.reserveStock(submission)
        }
    }
    
    @Test func `when confirm reservation succeeds returns confirmed response`() async throws {
        // Arrange: NetworkFetching(spystub(success)); instantiate the SUT (APIClient); ConfirmOrderRequest; OrderConfirmResponse
        let inputReservationID = UUID()
        let targetConfirmOrderRequest = ConfirmOrderRequest(reservationID: inputReservationID)
        
        let expectedOrderConfirmResponse = OrderConfirmResponse.fixture(
            isSuccess: true
        )
        let responseData = try JSONEncoder().encode(expectedOrderConfirmResponse)
        
        let networkFetchingSpyStub = NetworkFetchingSpyStub(
            result: .success(responseData)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingSpyStub)
        
        // Act by calling the confirmReservation
        let response = try await apiClient.confirmReservation(reservationID: inputReservationID)
        
        // Assert: outgoing request body matches submission
        let request = try #require(networkFetchingSpyStub.receivedRequest)
        let receivedData = try #require(request.httpBody)
        let receivedConfirmOrderRequest = try JSONDecoder().decode(ConfirmOrderRequest.self, from: receivedData)
        #expect(receivedConfirmOrderRequest == targetConfirmOrderRequest)
        
        // Assert: decoded response matches expected result
        #expect(response == expectedOrderConfirmResponse)
    }
    
    @Test func `when confirm reservation fails returns failure response`() async throws {
        // Arrange: NetworkFetching(spystub(success)); instantiate the SUT (APIClient); ConfirmOrderRequest; OrderConfirmResponse
        let inputReservationID = UUID()
        let targetConfirmOrderRequest = ConfirmOrderRequest(reservationID: inputReservationID)
        
        let expectedOrderConfirmResponse = OrderConfirmResponse.fixture(
            isSuccess: false
        )
        let responseData = try JSONEncoder().encode(expectedOrderConfirmResponse)
        
        let networkFetchingSpyStub = NetworkFetchingSpyStub(
            result: .success(responseData)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingSpyStub)
        
        // Act by calling the confirmReservation
        let response = try await apiClient.confirmReservation(reservationID: inputReservationID)
        
        // Assert: outgoing request body matches submission
        let request = try #require(networkFetchingSpyStub.receivedRequest)
        let receivedData = try #require(request.httpBody)
        let receivedConfirmOrderRequest = try JSONDecoder().decode(ConfirmOrderRequest.self, from: receivedData)
        #expect(receivedConfirmOrderRequest == targetConfirmOrderRequest)
        
        // Assert: decoded response matches expected result
        #expect(response == expectedOrderConfirmResponse)
    }
    
    @Test func `when confirm reservation encounters error throws received error`() async throws {
        // Arrange: NetworkFetching(stub(failure)); instantiate the SUT (APIClient);
        let networkError = URLError(.networkConnectionLost)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .failure(networkError)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingStub)
        
        // Act + Assert
        await #expect(throws: URLError.self) {
            try await apiClient.confirmReservation(reservationID: UUID())
        }
    }
    
    
    @Test func `when release reservation succeeds returns response`() async throws {
        // Arrange: NetworkFetching(spystub(success)); instantiate the SUT (APIClient); ConfirmOrderRequest; OrderReleaseResponse
        let inputReservationID = UUID()
        let targetConfirmOrderRequest = ConfirmOrderRequest(reservationID: inputReservationID)
        
        let expectedOrderReleaseResponse = OrderReleaseResponse.fixture(
            isSuccess: true
        )
        let responseData = try JSONEncoder().encode(expectedOrderReleaseResponse)
        
        let networkFetchingSpyStub = NetworkFetchingSpyStub(
            result: .success(responseData)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingSpyStub)
        
        // Act by calling the releaseReservation
        let response = try await apiClient.releaseReservation(reservationID: inputReservationID)
        
        // Assert: outgoing request body matches submission
        let request = try #require(networkFetchingSpyStub.receivedRequest)
        let receivedData = try #require(request.httpBody)
        let receivedConfirmOrderRequest = try JSONDecoder().decode(ConfirmOrderRequest.self, from: receivedData)
        #expect(receivedConfirmOrderRequest == targetConfirmOrderRequest)
        
        // Assert: decoded response matches expected result
        #expect(response == expectedOrderReleaseResponse)
    }
    
    @Test func `when release reservation fails returns failure response`() async throws {
        // Arrange: NetworkFetching(spystub(success)); instantiate the SUT (APIClient); ConfirmOrderRequest; OrderReleaseResponse
        let inputReservationID = UUID()
        let targetConfirmOrderRequest = ConfirmOrderRequest(reservationID: inputReservationID)
        
        let expectedOrderReleaseResponse = OrderReleaseResponse.fixture(
            isSuccess: false
        )
        let responseData = try JSONEncoder().encode(expectedOrderReleaseResponse)
        
        let networkFetchingSpyStub = NetworkFetchingSpyStub(
            result: .success(responseData)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingSpyStub)
        
        // Act by calling the releaseReservation
        let response = try await apiClient.releaseReservation(reservationID: inputReservationID)
        
        // Assert: outgoing request body matches submission
        let request = try #require(networkFetchingSpyStub.receivedRequest)
        let receivedData = try #require(request.httpBody)
        let receivedConfirmOrderRequest = try JSONDecoder().decode(ConfirmOrderRequest.self, from: receivedData)
        #expect(receivedConfirmOrderRequest == targetConfirmOrderRequest)
        
        // Assert: decoded response matches expected result
        #expect(response == expectedOrderReleaseResponse)
    }
    
    @Test func `when release reservaation encounters error throws received error`() async throws {
        // Arrange: NetworkFetching(stub(failure)); instantiate the SUT (APIClient);
        let networkError = URLError(.networkConnectionLost)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .failure(networkError)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingStub)
        
        // Act + Assert
        await #expect(throws: URLError.self) {
            try await apiClient.releaseReservation(reservationID: UUID())
        }
    }
    
    // MARK: BannerFetching
    // fetchBanners() async throws -> [BannerItem]
    @Test func `when fetch banners succeeds returns BannerItems`() async throws {
        // Arrange the inputs: NetworkFetching(stub(success - [BannerItem])); instantiate the SUT (APIClient)
        let expectedItemA = BannerItem.fixture()
        let expectedItemB = BannerItem.fixture()
        let expectedBannerItems: [BannerItem] = [
            expectedItemA, expectedItemB
        ]
        let data = try JSONEncoder().encode(expectedBannerItems)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .success(data)
        )
        
        let apiClient = APIClient(
            networkFetching: networkFetchingStub
        )
        
        // Act by calling the fetchBanners
        let bannerItems = try await apiClient.fetchBanners()
        
        // Assert
        // Two events was received
        #expect(bannerItems.count == 2)
        // the first one
        let firstBannerItem = try #require(bannerItems.first)
        #expect(firstBannerItem == expectedItemA)
        
        // the second one
        let secondBannerItem = try #require(bannerItems.last)
        #expect(secondBannerItem == expectedItemB)
    }
    
    @Test func `when fetch banners encounters error throws received error`() async throws {
        // Arrange: NetworkFetching(stub(failure)); instantiate the SUT (APIClient);
        let networkError = URLError(.networkConnectionLost)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .failure(networkError)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingStub)
        
        // Act + Assert
        await #expect(throws: URLError.self) {
            _ = try await apiClient.fetchBanners()
        }
    }
    
    // MARK: ImageFetching
    @Test func `when fetch image succeeds returns image data`() async throws {
        // Arrange the inputs: NetworkFetching(stub(success - data)); instantiate the SUT (APIClient)
        let expectedData = Data()
        let networkFetchingStub = NetworkFetchingStub(
            result: .success(expectedData)
        )
        
        let apiClient = APIClient(
            networkFetching: networkFetchingStub
        )
        
        // Act by calling the fetchImage
        let receivedData = try await apiClient.fetchImage(fromPath: "")
        
        // Assert
        #expect(expectedData == receivedData)
    }
    
    @Test func `when fetch image encounters error throws received error`() async throws {
        // Arrange: NetworkFetching(stub(failure)); instantiate the SUT (APIClient);
        let networkError = URLError(.networkConnectionLost)
        
        let networkFetchingStub = NetworkFetchingStub(
            result: .failure(networkError)
        )
        
        let apiClient = APIClient(networkFetching: networkFetchingStub)
        
        // Act + Assert
        await #expect(throws: URLError.self) {
            _ = try await apiClient.fetchImage(fromPath: "")
        }
    }
}
