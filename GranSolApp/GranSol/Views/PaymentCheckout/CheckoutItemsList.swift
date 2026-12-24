import SwiftUI

struct CheckoutItemsList: View {
    @ObservedObject var viewModel: ViewModel
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(viewModel.headerText)
                .font(.title)
                .frame(maxWidth: .infinity, alignment: .topLeading) // 置左
            
            ScrollView {
                ForEach(viewModel.visibleItems) { item in
                    CheckoutItemRow(viewModel: .init(orderItem: item))
                }
                
                if viewModel.shouldShowExpandButton {
                    if viewModel.isExpanded {
                        ForEach(viewModel.collapsibleItems) { item in
                            CheckoutItemRow(viewModel: .init(orderItem: item))
                        }
                        .transition(.opacity)
                    }
                    
                    Button {
                        withAnimation(.smooth) {
                            viewModel.toggleExpanded()
                        }
                    } label: {
                        HStack {
                            Text(viewModel.expandButtonText)
                            Image(systemName: viewModel.expanedButtonSFSymbolText)
                        }
                    }
                    .contentTransition(.identity)
                    .foregroundStyle(.gray)
                }
            }
        }
        .padding()
        .background(.white)
    }
}
#Preview("items") {
    CheckoutItemsList(
        viewModel: .init(items: [
            OrderItem(item: .previewStockFive),
            OrderItem(item: .previewStockFive),
            OrderItem(item: .previewStockFive),
        ])
    )
}

#Preview("0item") {
    CheckoutItemsList(
        viewModel: .init(items: [])
    )
    .background(.blue)
}
