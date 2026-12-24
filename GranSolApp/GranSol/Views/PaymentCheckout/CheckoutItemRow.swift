import SwiftUI

struct CheckoutItemRow: View {
    let viewModel: ViewModel
    
    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            Image(systemName: "photo")
                .resizable()
                .frame(width: 80, height: 80)
                .padding()
            
            Text(viewModel.name)
                .font(.title3)
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 10) {
                Text(viewModel.price)
                    .font(.title3)
                
                Text(viewModel.itemCount)
                    .foregroundStyle(.gray)
            }
            .padding(.trailing, 10)
        }
    }
}

#Preview {
    CheckoutItemRow(
        viewModel: .init(
            orderItem: OrderItem(item: MenuItem.previewSampleMain)
        )
    )
}
