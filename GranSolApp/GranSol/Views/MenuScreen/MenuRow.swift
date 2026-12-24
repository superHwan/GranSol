//
//  MenuRow.swift

import SwiftUI

struct MenuRow: View {
    let viewModel: ViewModel
    @State private var isPresentingDetail = false
    @EnvironmentObject private var orderController: OrderController
    
    var body: some View {
        VStack {
            Color.white
                .overlay {
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                }
                .frame(height: 120)
            
            VStack(alignment: .leading, spacing: 10) {
                Text(viewModel.name)
                    .font(.title2)
                
                if let spicy = viewModel.spicy {
                    Text(spicy)
                        .font(.body)
                        .foregroundStyle(.orange)
                        .padding(3)
                        .background(
                            Rectangle()
                                .stroke(.red, lineWidth: 1)
                        )
                }
                
                HStack {
                    Text(viewModel.price)
                        .font(.title2.bold())
                    
                    Spacer()
                    
                    Button {
                        isPresentingDetail.toggle()
                    } label: {
                        Rectangle().fill(.black)
                            .overlay {
                                Text("详情")
                                    .foregroundStyle(.white)
                                    .font(.title2.bold())
                            }
                            .frame(width: 80, height: 40)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 250)
        .navigationDestination(isPresented: $isPresentingDetail) {
            MenuItemDetail(
                viewModel: .init(
                    item: viewModel.item,
                    orderController: orderController
                )
            )
        }
    }
}

#Preview {
    NavigationStack {
        MenuRow(
            viewModel: .init(item: .previewSampleMain)
        )
    }
    .environmentObject(OrderController())
}
