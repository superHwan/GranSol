//
//  MenuRow.ViewModel.swift
import Foundation

extension MenuRow {
    struct ViewModel {
        let name: String
        let spicy: String?
        let price: String
        
        let item: MenuItem
        
        init(item: MenuItem) {
            self.item = item
            
            self.name = item.name
            self.price = String(format: "¥%.1f", item.price)
            self.spicy = item.spicy ? "辣" : .none
        }
    }
}
