// 对应测试在使用部分 MenuItemDetailViewModelTests、OrderItemDetailViewModelTests

import Combine
import SwiftUI

extension QuantityStepper {
    @MainActor
    class ViewModel: ObservableObject {
        var quantity: Int
        let onMinus: () -> Void
        var minusSymbolText: String
        let onPlus: () -> Void
        var plusSymbolText: String
        
        init(quantity: Int,
             onMinus: @escaping () -> Void,
             minusSymbolText: String = "minus.circle",
             onPlus: @escaping () -> Void,
             plusSymbolText: String = "plus.circle"
        ) {
            self.quantity = quantity
            self.onMinus = onMinus
            self.minusSymbolText = minusSymbolText
            self.onPlus = onPlus
            self.plusSymbolText = plusSymbolText
        }
    }
}
