@testable import GranSol
import Testing
import Foundation

@MainActor
struct PaymentCheckoutViewModelTests {
    let dummyDismissClosure: () -> Void = {}
    
    // MARK: price text
    @Test func `when order is empty equals 0`() {
        // Arrange inputs: OrderController(empty); instantiate the SUT
        let expectedPriceText = "0.0"
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let viewModel = PaymentCheckout.ViewModel(
            orderController: orderController,
            stockReserving: StockReservingDummy(),
            paymentProcessing: PaymentProcessingDummy(),
            onAlertDismiss: dummyDismissClosure
        )
        
        // Act by reading the price value + Assert
        #expect(viewModel.priceText == expectedPriceText)
    }
    
    @Test func `when order is not empty equals total`() {
        // Arrange inputs: OrderController(added item); instantiate the SUT
        let expectedPriceText = "10.0"
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: MenuItem.fixture(price: 9))
        orderController.addToOrder(item: MenuItem.fixture(price: 1))
        
        let viewModel = PaymentCheckout.ViewModel(
            orderController: orderController,
            stockReserving: StockReservingDummy(),
            paymentProcessing: PaymentProcessingDummy(),
            onAlertDismiss: dummyDismissClosure
        )
        
        // Act by reading the price value + Assert
        #expect(viewModel.priceText == expectedPriceText)
    }
    
    // MARK: payment flow
    @Test func `on checkout button taps, submits order and starts payment processing`() async {
        // Arrange inputs: OrderController(add item), PaymentProcessing(spy); instantiate the SUT
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: .fixture())
        
        let paymentProcessingSpy = PaymentProcessingSpy()
        
        let viewModel = PaymentCheckout.ViewModel(
            orderController: orderController,
            stockReserving: StockReservingDummy(),
            paymentProcessing: paymentProcessingSpy,
            onAlertDismiss: {}
        )
        
        // Act by calling the chekout
        await viewModel.checkout()
        
        // Assert the order is the given one
        #expect(paymentProcessingSpy.receivedOrder == orderController.order)
    }
    
    // MARK: reserveStock
    @Test func `uses the right orderSubmission`() async throws {
        // Arrange: OrderController(added items), OrderSubmission, StockReserving(Spy)
        let item = MenuItem.fixture(name: "A", id: UUID())
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: item, quantity: 2)
        
        let expectedOrderSubmission = OrderSubmission(items: [
            OrderSubmissionItem(menuItemID: item.id, quantity: 2, name: item.name)
        ])
        
        let stockReservingSpy = StockReservingSpy()
        
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingSpy,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: dummyDismissClosure)
        
        // Act by calling reserveStock
        try await viewModel.reserveStock()
        
        // Assert the orderSubmission is the given one
        #expect(stockReservingSpy.orderSubmission == expectedOrderSubmission)
    }
    
    @Test func `when stock has insufficient items throws CheckoutError insufficientStock`() async {
        // Arrange inputs: OrderController, PaymentProcessing(dummy), closure(dummy), StockReserving(Stub-success), OrderReservationResponse(false)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let expectedInsufficientStockItems: [InsufficientStockItem] = [
            .fixture(name: "A", availableStock: 1),
            .fixture(name: "B", availableStock: 2),
        ]
        let stockReservingStub = StockReservingStub(
            orderSubmissionResult: .success(
                OrderReservationResponse(isSuccess: false, reservationID: nil, insufficientItems: expectedInsufficientStockItems)
            )
        )
        
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: dummyDismissClosure)
        
        // Act by calling reserveStock + Assert the error
        await #expect(throws: PaymentCheckout.CheckoutError.insufficientStock(items: expectedInsufficientStockItems)) {
            try await viewModel.reserveStock()
        }
    }
    
    @Test func `when stock has enough items gets reservationID`() async throws {
        // Arrange inputs: StockReserving(Stub-success), UUID, OrderReservationResponse(true+UUID)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let expectedID = UUID()
        
        let stockReservingStub = StockReservingStub(
            orderSubmissionResult: .success(
                OrderReservationResponse(isSuccess: true, reservationID: expectedID, insufficientItems: [])
            )
        )
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: dummyDismissClosure)
        
        // Act by calling reserveStock
        try await viewModel.reserveStock()
        
        // Assert the id is the given one
        let reservationID = try #require(viewModel.reservationID)
        #expect(reservationID == expectedID)
    }
    
    @Test func `when reserve network failure throws CheckoutError networkError`() async {
        // Arrange inputs: StockReserving(Stub-failure), networkError
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let expectedError = PaymentCheckout.CheckoutError.networkError(error: URLError(.badURL))
        let stockReservingStub = StockReservingStub(
            orderSubmissionResult: .failure(expectedError)
        )
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: dummyDismissClosure)
        
        // Act by calling reserveStock + Assert the error
        await #expect(throws: expectedError) {
            try await viewModel.reserveStock()
        }
    }
    
    // MARK: confirmReservation
    @Test func `when confirm fails throws CheckoutError confirmStockFailed`() async throws {
        // Arrange inputs: StockReserving(Stub-success), OrderConfirmResponse(false); run reserveStock()(set reservationID)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let expectedError = PaymentCheckout.CheckoutError.confirmStockFailed
        let stockReservingStub = StockReservingStub(
            confirmReservationResult: .success(
                OrderConfirmResponse(isSuccess: false, message: "")
            )
        )
        
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: dummyDismissClosure)
        
        try await viewModel.reserveStock()
        
        // Act by calling confirmReservation + Assert the error
        await #expect(throws: expectedError) {
            try await viewModel.confirmReservation()
        }
    }
    
    @Test func `when confirm network failure throws CheckoutError networkError`() async throws {
        // Arrange inputs: StockReserving(Stub-failure), networkError; run reserveStock()(set reservationID)
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let expectedError = PaymentCheckout.CheckoutError.networkError(error: URLError(.badURL))
        let stockReservingStub = StockReservingStub(
            confirmReservationResult: .failure(expectedError)
        )
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: dummyDismissClosure)
        
        try await viewModel.reserveStock()
        
        // Act by calling confirmReservation + Assert the error
        await #expect(throws: expectedError) {
            try await viewModel.confirmReservation()
        }
    }
    
    // MARK: alert - reserveStock
    @Test func `when stock is insufficient shows stock alert`() async throws {
        // Arrange inputs: StockReserving(Stub-success), OrderReservationResponse(false); related messages
        let expectedTitle = "商品库存不足"
        let expectedMessageText = "A仅剩1件，B仅剩2件"
        let expectedDismissText = "我知道了"
        var actionDidRun = false
        
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        
        let expectedInsufficientStockItems: [InsufficientStockItem] = [
            .fixture(name: "A", availableStock: 1),
            .fixture(name: "B", availableStock: 2),
        ]
        let stockReservingStub = StockReservingStub(
            orderSubmissionResult: .success(
                OrderReservationResponse(isSuccess: false, reservationID: nil, insufficientItems: expectedInsufficientStockItems)
            )
        )
        
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: { actionDidRun = true })
        
        // Act by calling checkout + tapping the dismiss button
        await viewModel.checkout()
        viewModel.alertViewModel?.dismissButtonAction()
        
        // Assert the text of alert: isSuccess-false
        #expect(viewModel.alertViewModel?.title == expectedTitle)
        #expect(viewModel.alertViewModel?.messageText == expectedMessageText)
        #expect(viewModel.alertViewModel?.dismissButtonText == expectedDismissText)
        #expect(viewModel.showingAlert == true)
        
        // Assert the alert dismiss button has been run
        #expect(actionDidRun)
    }
    
    // MARK: alert - confirmReservation
    @Test func `when confirm reservation fails shows confirm failed alert`() async {
        // Arrange inputs: StockReserving(Stub-success), OrderConfirmResponse(false); related messages
        let expectedTitle = "下单失败"
        let expectedMessageText = "已支付，但无法扣减商品库存，请联系现场服务员为您下单。"
        let expectedDismissText = "我知道了"
        var actionDidRun = false
        
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let stockReservingStub = StockReservingStub(
            confirmReservationResult: .success(
                OrderConfirmResponse(isSuccess: false, message: "")
            )
        )
        
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: { actionDidRun = true })
        
        
        // Act by calling checkout + tapping the dismiss button
        await viewModel.checkout()
        viewModel.alertViewModel?.dismissButtonAction()
        
        // Assert the text of alert: isSuccess-false
        #expect(viewModel.alertViewModel?.title == expectedTitle)
        #expect(viewModel.alertViewModel?.messageText == expectedMessageText)
        #expect(viewModel.alertViewModel?.dismissButtonText == expectedDismissText)
        #expect(viewModel.showingAlert == true)
        
        // Assert the alert dismiss button has been run
        #expect(actionDidRun)
    }
    
    @Test func `when network error shows error alert`() async {
        // Arrange inputs: StockReserving(Stub-failure), networkError; related messages
        let expectedTitle = "网络异常"
        let expectedError = PaymentCheckout.CheckoutError.networkError(error: URLError(.badURL))
        let expectedMessageText = "请联系现场服务员。\n\(expectedError.localizedDescription)"
        let expectedDismissText = "我知道了"
        var actionDidRun = false
        
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        let stockReservingStub = StockReservingStub(
            confirmReservationResult: .failure(expectedError)
        )
        let viewModel = PaymentCheckout.ViewModel(orderController: orderController,
                                                  stockReserving: stockReservingStub,
                                                  paymentProcessing: PaymentProcessingDummy(),
                                                  onAlertDismiss: { actionDidRun = true })
        
        
        // Act by calling checkout + tapping the dismiss button
        await viewModel.checkout()
        viewModel.alertViewModel?.dismissButtonAction()
        
        // Assert the text of alert: isSuccess-false
        #expect(viewModel.alertViewModel?.title == expectedTitle)
        #expect(viewModel.alertViewModel?.messageText == expectedMessageText)
        #expect(viewModel.alertViewModel?.dismissButtonText == expectedDismissText)
        #expect(viewModel.showingAlert == true)
        
        // Assert the alert dismiss button has been run
        #expect(actionDidRun)
    }
    
    // MARK: alert - proceedToPayment
    @Test func `when payment fails shows information alert and configures alert action`() async {
        // Arrange inputs: OrderController(add item), PaymentProcessing(stub-failure); related messages
        let expectedTitle = "支付失败"
        let expectedMessageText = "请联系现场服务员。"
        let expectedDismissText = "关闭"
        var actionDidRun = false
        
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: .fixture())
        
        let paymentProcessingStub = PaymentProcessingStub(
            result: .failure(TestError(id: 1))
        )
        
        let viewModel = PaymentCheckout.ViewModel(
            orderController: orderController,
            stockReserving: StockReservingDummy(),
            paymentProcessing: paymentProcessingStub,
            onAlertDismiss: { actionDidRun = true }
        )
        
        // Act by calling checkout + tapping the dismiss button
        await viewModel.checkout()
        viewModel.alertViewModel?.dismissButtonAction()
        
        // Assert the text of alert: success
        #expect(viewModel.showingAlert == true)
        #expect(viewModel.alertViewModel?.title == expectedTitle)
        #expect(viewModel.alertViewModel?.messageText == expectedMessageText)
        #expect(viewModel.alertViewModel?.dismissButtonText == expectedDismissText)
        
        // Assert the alert dismiss button has been run
        #expect(actionDidRun)
    }
    
    // MARK: alert - succeed
    @Test func `when all succeed shows confirmation alert`() async {
        // Arrange inputs: PaymentProcessing(stub-success), StockReserving(Stub-success); related messages
        let expectedTitle = "下单成功"
        let expectedMessageText = "请稍候，菜品正在加速制作。"
        let expectedDismissText = "确认"
        
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: .fixture())
        
        
        let paymentProcessingStub = PaymentProcessingStub(
            result: .success(())
        )
        
        let viewModel = PaymentCheckout.ViewModel(
            orderController: orderController,
            stockReserving: StockReservingStub(), // 默认全为 success
            paymentProcessing: paymentProcessingStub,
            onAlertDismiss: dummyDismissClosure
        )
        
        // Act by calling checkout
        await viewModel.checkout()
        
        // Assert the text of alert: success
        #expect(viewModel.showingAlert == true)
        #expect(viewModel.alertViewModel?.title == expectedTitle)
        #expect(viewModel.alertViewModel?.messageText == expectedMessageText)
        #expect(viewModel.alertViewModel?.dismissButtonText == expectedDismissText)
    }
    
    // MARK: alert - retry when payment fails
    @Test func `when payment fails alert shows retry`() async throws {
        // Arrange inputs: OrderController(add item), PaymentProcessing(spystub) related messages
        let expectedTitle = "支付失败"
        let expectedRetryText = "重试"
        
        let orderController = OrderController(
            orderStoring: OrderStoringFake()
        )
        orderController.addToOrder(item: .fixture())
        
        let paymentProcessingSS = PaymentProcessingSpyStub()
        
        let viewModel = PaymentCheckout.ViewModel(
            orderController: orderController,
            stockReserving: StockReservingDummy(),
            paymentProcessing: paymentProcessingSS,
            onAlertDismiss: dummyDismissClosure
        )
        
        // Act: first payment failed
        paymentProcessingSS.stubError = TestError(id: 1)
        await viewModel.checkout()
        
        // Assert: contains retry information
        #expect(viewModel.alertViewModel?.title == expectedTitle)
        #expect(viewModel.alertViewModel?.retryButtonText == expectedRetryText)
        
        // Act: tap the retry button and the second payment succeeded
        paymentProcessingSS.stubError = nil
        let retry = try #require(viewModel.alertViewModel?.retryButtonAction)
        retry()
        try await Task.sleep(for: .milliseconds(500)) // retry() contains Task
        
        // Assert: paid twice
        #expect(paymentProcessingSS.processCalledCount == 2)
        // Assert: without retry information
        #expect(viewModel.alertViewModel?.title == "下单成功")
        #expect(viewModel.alertViewModel?.retryButtonText == .none)
        #expect(viewModel.alertViewModel?.retryButtonAction == nil)
    }
}
