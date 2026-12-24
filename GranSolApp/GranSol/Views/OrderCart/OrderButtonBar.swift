import SwiftUI

struct OrderButtonBar: View {
    @ObservedObject private(set) var viewModel: OrderButton.ViewModel
    @EnvironmentObject private var orderController: OrderController
    @Environment(\.apiFetching) private var apiClient
    
    @State private var isPresentingPayment = false // 其用途更应该作为VM内属性，但 isPrsented 中$不会实现Binding<Bool>
    
    var body: some View {
        VStack {
            HStack(spacing: 0) {
                Button {
                    // 呈现 OrderItemsSheet（订单细节图）
                    withAnimation(AppConstants.Animations.orderItemsSheetAnimation) {
                        viewModel.toggleOrderItemsSheet()
                    }
                } label: {
                    Rectangle().fill(Color(.systemGray6))
                        .overlay {
                                HStack(spacing: 15) {
                                    ZStack(alignment: .center) {
                                        Image(systemName: "bag")
                                            .font(.largeTitle)
                                        
                                        Text(viewModel.itemsCount, format: .number)
                                            .contentTransition(.numericText())
                                            .padding(.top, 5)
                                    }
                                    
                                    Text(viewModel.priceText)
                                        .font(.title2)
                                    
                                    Spacer()
                                }
                                .padding(.leading, 20)
                            }
                        .foregroundStyle(.black)
                }
                .containerRelativeFrame(.horizontal) { width, _ in
                    return width * 0.7
                }
                
                Button {
                    // 支付页面
                    isPresentingPayment.toggle()
                } label: {
                    Rectangle().fill(.black)
                        .overlay {
                            Text(viewModel.checkoutBoxText)
                        }
                        .foregroundStyle(.white)
                        .font(.title2.bold())
                }
                .containerRelativeFrame(.horizontal) { width, _ in
                    return width * 0.3
                }
            }
        }
        .containerRelativeFrame(.vertical) { h, _ in
            return h * 0.1
        }
        .navigationDestination(
            isPresented:
                $isPresentingPayment
        ) {
            PaymentCheckout(
                viewModel: .init(orderController: orderController,
                                 stockReserving: apiClient,
                                 onAlertDismiss: { isPresentingPayment.toggle() })
            )
        }
    }
}

#Preview("items") {
    let orderController = OrderController()
    orderController.addToOrder(item:.previewSampleStarter)
    
    return NavigationStack {
        OrderButtonBar(
            viewModel: .init(orderController: orderController)
        )
        .environmentObject(orderController)
        .environment(\.apiFetching, APIClientPlaceholder())
    }
}

#Preview("0-item") {
    let orderController = OrderController()
    
    OrderButtonBar(
        viewModel: .init(orderController: orderController)
    )
    .environmentObject(orderController)
    .environment(\.apiFetching, APIClientPlaceholder())
}
