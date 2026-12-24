import SwiftUI

struct PaymentCheckout: View {
    @ObservedObject var viewModel: ViewModel
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    CheckoutItemsList(
                        viewModel: .init(items: viewModel.orderItems)
                    )
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                
                HStack {
                    HStack(alignment: .bottom, spacing: 0) {
                        Text(viewModel.pricePrefixText)
                        Text(viewModel.priceText)
                            .font(.title.bold())
                    }
                    Spacer()
                    
                    Button {
                        viewModel.checkout()
                    } label: {
                        Rectangle().fill(.black)
                            .overlay {
                                Text(viewModel.paymentBoxText)
                                    .foregroundStyle(.white)
                                    .font(.title2.bold())
                            }
                    }
                    .containerRelativeFrame([.horizontal, .vertical]) { length, axis in
                        if case .horizontal = axis {
                            return length * 0.3
                        } else {
                            return length * 0.1
                        }
                    }
                }
                .padding()
                .background(.white)
            }
            .navigationTitle(viewModel.headerText)
            .alert(
                viewModel.alertViewModel?.title ?? "",
                isPresented: $viewModel.showingAlert,
                presenting: viewModel.alertViewModel,
                actions: { alertViewModel in
                    // dismiss
                    Button {
                        alertViewModel.dismissButtonAction()
                    } label: {
                        Text(alertViewModel.dismissButtonText)
                    }
                    
                    // retry
                    if let retryText = alertViewModel.retryButtonText,
                       let retryAction = alertViewModel.retryButtonAction {
                        Button {
                            retryAction()
                        } label: {
                            Text(retryText)
                        }
                    }
                },
                message: { alertViewModel in
                    Text(alertViewModel.messageText)
                }
            )
        }
    }
}

#Preview("0item") {
    let orderController = OrderController()
    
    return PaymentCheckout(
        viewModel: .init(
            orderController: orderController,
            stockReserving: APIClientPlaceholder(),
            onAlertDismiss: {}
        )
    )
}
#Preview("items") {
    let orderController = OrderController()
    orderController.addToOrder(item:.previewSampleStarter)
    orderController.addToOrder(item:.previewStockFive)
    orderController.addToOrder(item:.previewStockFive)
    orderController.addToOrder(item:.previewStockFive)
    
    return PaymentCheckout(
        viewModel: .init(
            orderController: orderController,
            stockReserving: APIClientPlaceholder(),
            onAlertDismiss: {}
        )
    )
}
