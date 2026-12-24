import SwiftUI

struct QuantityStepper: View {
    @ObservedObject var viewModel: ViewModel
    
    var body: some View {
        HStack(alignment: .center) {
            Button {
                viewModel.onMinus()
            } label: {
                Image(systemName: viewModel.minusSymbolText)
            }
            .tint(.black)
            
            Text(viewModel.quantity, format: .number)
                .frame(minWidth: 20)
            
            Button {
                viewModel.onPlus()
            } label: {
                Image(systemName: viewModel.plusSymbolText)
            }
            .tint(.black)
        }
    }
}
