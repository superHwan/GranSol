import SwiftUI

struct OrderItemDetail: View {
    @ObservedObject var viewModel: ViewModel
    
    var body: some View {
        HStack(alignment: .center, spacing: 20) {
            Image(systemName: "photo")
                .resizable()
                .frame(width: 80, height: 80)
            
            VStack(alignment: .leading) {
                Text(viewModel.menuName)
                    .font(.title2)
                    .fontWeight(.light)
                
                Spacer()
                
                HStack(alignment: .center) {
                    Text(viewModel.priceText)
                        .font(.title3)
                    
                    Spacer()
                    
                    QuantityStepper(
                        viewModel: .init(
                            quantity: viewModel.quantity,
                            onMinus: viewModel.decreaseQuantity,
                            onPlus: viewModel.increaseQuantity
                        )
                    )
                    .font(.system(size: AppConstants.FontSize.buttonSize))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
    }
}



#Preview("single") {
    let orderController = OrderController()
    orderController.addToOrder(item:.previewSampleStarter)
    let orderItem = orderController.order.items.first!
    
    return OrderItemDetail(viewModel: .init(orderItem: orderItem, orderController: orderController))
}

#Preview("list") {
    let orderController = OrderController()
    orderController.addToOrder(item:.previewSampleStarter)
    orderController.addToOrder(item:.previewStockFive)
    let orderItems = orderController.order.items
    
    return ScrollView {
        ForEach(orderItems) { orderItem in
            OrderItemDetail(viewModel: .init(orderItem: orderItem, orderController: orderController))
                .padding(.vertical, 10)
        }
    }
    .padding(.horizontal, 10)
}
