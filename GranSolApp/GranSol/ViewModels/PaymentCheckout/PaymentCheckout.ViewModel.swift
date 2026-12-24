// 必有待支付菜品时，才呈现 OrderButton，才能进入到 PaymentCheckout，故必有价格和菜品
import Combine
import FlyPayments
import Foundation

extension PaymentCheckout {
    @MainActor
    class ViewModel: ObservableObject {
        private var cancellables = Set<AnyCancellable>()
        
        let headerText = "订单结算"
        // 底部支付区
        let paymentBoxText = "支付"
        let pricePrefixText = "待支付 ¥"
        @Published private(set) var priceText: String = "0.0"
        
        // 商品细节区
        let orderItems: [OrderItem]
        
        private let orderController: OrderController
        private let paymentProcessing: PaymentProcessing
        private let stockReserving: StockReserving
        
        // alert
        @Published var showingAlert = false
        private(set) var alertViewModel: OutcomeAlertViewModel?
        private let onAlertDismiss: () -> Void
        
        // reservation
        private(set) var reservationID: UUID?
        
        init(orderController: OrderController,
             stockReserving: StockReserving,
             paymentProcessing: PaymentProcessing = FlyPaymentsProcessor(apiKey: "GranSolFlyPay"),
             onAlertDismiss: @escaping () -> Void
        ) {
            self.orderController = orderController
            self.stockReserving = stockReserving
            self.paymentProcessing = paymentProcessing
            self.onAlertDismiss = onAlertDismiss
            self.orderItems = orderController.order.items
            
            orderController.$order
                .sink { [weak self] order in
                    guard let self else { return }
                    
                    if order.items.isEmpty {
                        self.priceText = "0.0"
                    } else {
                        self.priceText = String(format: "%.1f", order.total)
                    }
                }
                .store(in: &cancellables)
        }
        
        // MARK: payment
        func checkout() {
            Task {
                await checkout()
            }
        }
        
        func checkout() async {
            do {
                // 第一步：确认库存
                try await reserveStock()
                // 第二步：提交支付
                let paymentSucceeded = await proceedToPayment()
                // 第三步
                if paymentSucceeded { // 支付成功，扣减库存
                    try await confirmReservation()
                    
                    // 下单成功
                    alertViewModel = OutcomeAlertViewModel(
                        title: "下单成功",
                        messageText:  "请稍候，菜品正在加速制作。",
                        dismissButtonText: "确认",
                        dismissButtonAction: { [weak self] in
                            guard let self else { return }
                            self.orderController.reset() // flush the order
                            self.onAlertDismiss()
                        },
                        retryButtonText: nil,
                        retryButtonAction: .none
                    )
                    // 触发视图层呈现 alert
                    showingAlert = true
                } else { // 支付失败，释放库存
                    await releaseReservation()
                    
                    // alert 相关参数设置
                    alertViewModel = OutcomeAlertViewModel(
                        title: "支付失败",
                        messageText: "请联系现场服务员。",
                        dismissButtonText: "关闭",
                        dismissButtonAction: onAlertDismiss,
                        retryButtonText: "重试",
                        retryButtonAction: { [weak self] in
                            guard let self else { return }
                            self.checkout()
                        }
                    )
                    // 触发视图层呈现 alert
                    showingAlert = true
                }
                
            } catch let error as CheckoutError {
                switch error {
                case .insufficientStock(let insufficientItems):
                    let message = insufficientItems
                        .map {
                            return "\($0.name)仅剩\($0.availableStock)件"
                        }
                        .joined(separator: "，")
                    
                    // alert 相关参数设置
                    alertViewModel = OutcomeAlertViewModel(
                        title: "商品库存不足",
                        messageText: message,
                        dismissButtonText: "我知道了",
                        dismissButtonAction: onAlertDismiss
                    )
                    // 触发视图层呈现 alert
                    showingAlert = true
                    
                case .confirmStockFailed:
                    alertViewModel = OutcomeAlertViewModel(
                        title: "下单失败",
                        messageText: "已支付，但无法扣减商品库存，请联系现场服务员为您下单。",
                        dismissButtonText: "我知道了",
                        dismissButtonAction: onAlertDismiss
                    )
                    // 触发视图层呈现 alert
                    showingAlert = true
                    
                case .networkError(let error):
                    // alert 相关参数设置
                    alertViewModel = OutcomeAlertViewModel(
                        title: "网络异常",
                        messageText: "请联系现场服务员。\n\(error.localizedDescription)",
                        dismissButtonText: "我知道了",
                        dismissButtonAction: onAlertDismiss
                    )
                    // 触发视图层呈现 alert
                    showingAlert = true
                    
                }
            } catch {
                // alert 相关参数设置
                alertViewModel = OutcomeAlertViewModel(
                    title: "未知异常",
                    messageText: "请联系现场服务员。\n\(error.localizedDescription)",
                    dismissButtonText: "我知道了",
                    dismissButtonAction: onAlertDismiss
                )
                // 触发视图层呈现 alert
                showingAlert = true
                
            }
        }
        
        // 返回值可改进为 StockReserveResult: success/insufficientStock/networkError
        /// 待下单菜品库存检查，库存充足返回 true，库存不足返回 false
        func reserveStock() async throws {
            var submissionItems: [OrderSubmissionItem] = []
            
            for orderItem in orderItems {
                submissionItems.append(
                    OrderSubmissionItem(menuItemID: orderItem.item.id,
                                        quantity: orderItem.quantity,
                                        name: orderItem.item.name)
                )
            }
            
            let response: OrderReservationResponse
            do {
                response = try await stockReserving.reserveStock(
                    OrderSubmission(items: submissionItems)
                )
                
            } catch { // 网络异常
                throw CheckoutError.networkError(error: error)
            }
            
            
            if !response.isSuccess { // 库存不足
                throw CheckoutError.insufficientStock(items: response.insufficientItems)
            }
            
            // 库存充足
            self.reservationID = response.reservationID
        }
        
        func proceedToPayment() async -> Bool {
            do {
                try await paymentProcessing.process(order: orderController.order)
                return true // 支付成功
            } catch { // 支付失败
                return false
            }
        }
        
        /// 扣减库存
        func confirmReservation() async throws {
            guard let reservationID else { return }
            
            let response: OrderConfirmResponse
            do {
                response = try await stockReserving.confirmReservation(reservationID: reservationID)
            } catch { // 网络异常
                throw CheckoutError.networkError(error: error)
            }
            
            if !response.isSuccess { // 库存扣减失败
                throw CheckoutError.confirmStockFailed
            }
        }
        
        func releaseReservation() async {
            guard let reservationID else { return }
            let _ = try? await stockReserving.releaseReservation(reservationID: reservationID)
        }
    }
    
    enum CheckoutError: Error, Equatable {
        case insufficientStock(items: [InsufficientStockItem])
        case confirmStockFailed
        case networkError(error: Error)
        
        static func == (lhs: CheckoutError, rhs: CheckoutError) -> Bool {
            return lhs.localizedDescription == rhs.localizedDescription
        }
    }
}
