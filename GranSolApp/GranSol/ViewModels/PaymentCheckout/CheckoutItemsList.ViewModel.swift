import Combine

extension CheckoutItemsList {
    @MainActor
    class ViewModel: ObservableObject {
        let headerText = "商品明细"
        
        var visibleItems: [OrderItem] // 非折叠区
        var collapsibleItems: [OrderItem] // 折叠区
        var collapsibleCount: Int // 折叠区的菜品总数
        
        var shouldShowExpandButton: Bool // 是否有折叠区
        // 折叠区按钮文本
        var expandButtonText: String {
            guard shouldShowExpandButton else { return "" }
            return isExpanded ? "点击收起" : "展开更多（共\(collapsibleCount)件）"
        }
        var expanedButtonSFSymbolText: String {
            isExpanded ? "chevron.up" : "chevron.down"
        }
        
        @Published private(set) var isExpanded = false // 是否展开折叠区
        
        init(items: [OrderItem]) {
            let count = items.count
            
            if count <= 2 {
                visibleItems = items
                collapsibleItems = []
                shouldShowExpandButton = false
            } else {
                visibleItems = Array(items.prefix(2))
                collapsibleItems = Array(items.dropFirst(2))
                shouldShowExpandButton = true
            }
            
            self.collapsibleCount = collapsibleItems.reduce(0) {
                $0 + $1.quantity
            }
        }
        
        func toggleExpanded() {
            isExpanded.toggle()
        }
    }
}
