// 优化：可做成 .transition(.move(edge: .bottom))，而不用 animation

import SwiftUI

struct OrderButton: View {
    @StateObject var viewModel: ViewModel
    @EnvironmentObject private var orderController: OrderController
    
    // 左侧栏展示订单细节相关
    @State private var buttonHeight: CGFloat = .zero
    @State private var screenHeight: CGFloat = .zero
    @State private var detailHeight: CGFloat = .zero
    
    var body: some View {
        
        ZStack(alignment: .bottomTrailing) {
            if viewModel.showingOrderItems {
                Color.gray.opacity(0.4)
                    .frame(maxHeight: .infinity)
                    .onTapGesture {
                        withAnimation(AppConstants.Animations.orderItemsSheetAnimation) {
                            viewModel.toggleOrderItemsSheet()
                        }
                    }
                    .transition(.opacity)
            }
            
            OrderItemsSheet(viewModel: .init(orderController: orderController))
                .frame(height: min(detailHeight, screenHeight * 0.75))
                .offset(y: detailHeight)
                .offset(y: viewModel.showingOrderItems ? -(min(screenHeight * 0.75, detailHeight) + buttonHeight) : 0)
            
            OrderButtonBar(
                viewModel: viewModel
            )
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.frame(in: .global).height
            } action: { newValue in
                self.screenHeight = newValue * 10
                self.buttonHeight = newValue
            }
        }
        .onPreferenceChange(OrderItemsSheetHeightKey.self) { value in
            self.detailHeight = value
        }
        .frame(maxWidth: .infinity)
        .opacity(viewModel.showingOrderButton ? 1 : 0) // 无商品不呈现
        .animation(.linear, value: viewModel.showingOrderButton)
    }
}

#Preview("0-item") {
    let orderController = OrderController()
    
    return NavigationStack {
        OrderButton(
            viewModel: .init(orderController: orderController)
        )
        .environmentObject(orderController)
        .environment(\.apiFetching, APIClientPlaceholder())
    }
}

#Preview("items") {
    let orderController = OrderController()
    orderController.addToOrder(item:.previewSampleStarter)
    orderController.addToOrder(item:.previewStockFive)
    orderController.addToOrder(item:.previewStockFive)
    orderController.addToOrder(item:.previewStockFive)
    
    return NavigationStack {
        ZStack(alignment: .bottom) {
            ScrollView {
                ForEach(1..<20) { num in
                    Text("\(num)")
                        .frame(height: 50)
                }
            }
            OrderButton(
                viewModel: .init(orderController: orderController)
            )
                .environmentObject(orderController)
        }
        .ignoresSafeArea(edges: [.bottom])
    }
    .environment(\.apiFetching, APIClientPlaceholder())
}
