//
//  MenuItemDetail.swift

import SwiftUI

struct MenuItemDetail: View {
    @ObservedObject private(set) var viewModel: ViewModel
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "photo")
                        .resizable()
                        .frame(height: 200)
                    
                    Text(viewModel.name)
                        .font(.largeTitle)
                        .bold()
                    
                    if let spicy = viewModel.spicy {
                        Text(spicy)
                            .font(.body)
                            .foregroundStyle(.red)
                            .padding(3)
                            .background(
                                Rectangle()
                                    .stroke(.red, lineWidth: 1)
                            )
                    }
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            
            MenuItemDetailBottomBar(viewModel: viewModel)
        }
        .ignoresSafeArea(.container, edges: [.bottom])
    }
}

#Preview("spicy") {
    let orderController = OrderController()
    
    MenuItemDetail(viewModel:
            .init(
                item: MenuItem.previewSampleMain,
                orderController: orderController
            )
    )
    .environmentObject(OrderController())
    .environmentObject(OrderController())
}

#Preview("normal") {
    let orderController = OrderController()
    
    MenuItemDetail(viewModel:
            .init(
                item: MenuItem.previewStockIntMax,
                orderController: orderController)
    )
    .environmentObject(OrderController())
    .environmentObject(OrderController())
}
