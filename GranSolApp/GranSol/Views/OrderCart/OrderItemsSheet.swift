import SwiftUI

struct OrderItemsSheet: View {
    @ObservedObject var viewModel: ViewModel
    @EnvironmentObject var orderController: OrderController
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack(alignment: .center) {
                    Text(viewModel.countText)
                        .kerning(3)
                    
                    Spacer()
                    
                    Button {
                        viewModel.reset()
                    } label: {
                        Image(systemName: viewModel.resetButtonSymbolName)
                    }
                    .foregroundStyle(.gray)
                }
                .font(.system(size: AppConstants.FontSize.buttonSize))
                .padding(.vertical, 15)
                
                Rectangle()
                    .frame(height: 1)
                
                ForEach(viewModel.items) { orderItem in
                    OrderItemDetail(
                        viewModel: .init(
                            orderItem: orderItem,
                            orderController: orderController
                        )
                    )
                    .padding(.vertical, 5)
                }
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 30)
            .overlay {
                GeometryReader { proxy in
                    Color.clear
                        .preference(key: OrderItemsSheetHeightKey.self, value: proxy.size.height)
                }
            }
        }
        .background(.white)
    }
}

#Preview {
    let orderController = OrderController()
    orderController.addToOrder(item:.previewSampleStarter)
    orderController.addToOrder(item:.previewStockFive)
    orderController.addToOrder(item:.previewStockFive)
    orderController.addToOrder(item:.previewStockFive)
    let orderItems = orderController.order.items
    
    return OrderItemsSheet(
        viewModel: .init(orderController: orderController)
    )
    .environmentObject(orderController)
}
