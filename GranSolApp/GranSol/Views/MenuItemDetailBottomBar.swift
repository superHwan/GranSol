//
//  MenuItemDetailBottomBar.swift

import SwiftUI

struct MenuItemDetailBottomBar: View {
    @ObservedObject var viewModel: MenuItemDetail.ViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
            
            VStack(alignment: .leading) {
                HStack(alignment: .center) {
                    Text(viewModel.previewTotalPriceText)
                    
                    Spacer()
                    
                    QuantityStepper(viewModel: .init(
                        quantity: viewModel.preQuantity,
                        onMinus: viewModel.decreaseQuantity,
                        onPlus: viewModel.increaseQuantity
                    ))
                }
                .font(.system(size: AppConstants.FontSize.buttonSize))
                
                Button {
                    viewModel.addItemToOrder()
                    dismiss()
                } label: {
                    Text("加入购物袋")
                        .font(.system(size: 25))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                }
                .frame(height: 70)
                .frame(maxWidth: .infinity)
                .background(
                    Rectangle()
                        .fill(.black)
                )
            }
            .padding([.horizontal, .top], 20)
            .padding(.bottom, 50)
        }
        .frame(height: 150)
        .frame(maxWidth: .infinity)
    }
}

struct MenuItemDetailBottomBarPreviews: PreviewProvider {
    static let orderController = OrderController()
    
    static let vm = MenuItemDetail.ViewModel(
        item: MenuItem.previewStockIntMax,
        orderController: orderController)
    
    static var previews: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .frame(maxHeight: .infinity)
            
            MenuItemDetailBottomBar(viewModel: vm)
                .environmentObject(orderController)
        }
        .ignoresSafeArea(.container, edges: [.bottom])
    }
}
