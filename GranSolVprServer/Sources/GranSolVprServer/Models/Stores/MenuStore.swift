//
//  MenuStore.swift
// 持有菜单数据，并动态修改库存
import Foundation

actor MenuStore {
    private var menu: [MenuItem]
    private var reservations: [OrderReservation] = [] // 未过期的库存预留记录
    private let dateProviding: any DateProviding
    private let reservationTTL: TimeInterval // 预留过期时间
    
    init(menu: [MenuItem],
         dateProviding: any DateProviding = DateProvider(),
         reservationTTL: TimeInterval = 15 * 60
    ) {
        self.menu = menu
        self.dateProviding = dateProviding
        self.reservationTTL = reservationTTL
    }
    
    func getAll() -> [MenuItem] {
        menu
    }
    
    /// 仅测试用，读取未过期的库存预留记录（reservations）
    internal func getReservationsSnapshot() -> [OrderReservation] {
        return reservations.map { $0 }
    }
    
    /// 预留库存：校验可用库存，锁定 15 min；成功返回reservationID；失败返回库存不足的品
    func reserveStock(for order: OrderSubmission) -> OrderReservationResponse {
        print("reserveStock(for:)")
        cleanupExpiredReservation() // 清过期失效的预留
        
        var reservedItems: [ReservedItem] = []
        let createdDate = dateProviding.now()
        let expiresDate = createdDate.addingTimeInterval(reservationTTL)
        
        // 遍历菜单，建立 id -> MenuItem 的映射
        var lookupTable: [UUID : MenuItem] = [:]
        for item in menu {
            lookupTable[item.id] = item
        }
        
        // 遍历订单内的菜品
        var insufficientItems: [InsufficientStockItem] = []
        
        let items = order.items
        for submissionItem in items {
            guard let menuItem = lookupTable[submissionItem.menuItemID] else {
                // 菜品不存在
                insufficientItems.append(
                    InsufficientStockItem(
                        menuItemId: submissionItem.menuItemID,
                        name: submissionItem.name,
                        availableStock: 0)
                )
                continue
            }
            let availableStock = menuItem.stock - getReservedQuantity(for: menuItem.id)
            if availableStock >= submissionItem.quantity { // 库存充足
                reservedItems.append(
                    ReservedItem(menuItemID: menuItem.id, quantity: submissionItem.quantity)
                )
            } else { // 库存不足
                insufficientItems.append(
                    InsufficientStockItem(
                        menuItemId: menuItem.id,
                        name: menuItem.name,
                        availableStock: menuItem.stock)
                )
            }
        }
        
        // 情况一：某菜品库存不足的情况
        if !insufficientItems.isEmpty {
            print("--- ❌❌ 库存不足 ❌❌ ---")
            return OrderReservationResponse(
                isSuccess: false,
                reservationID: nil,
                insufficientItems: insufficientItems
            )
        }
        
        // 情况二：库存均充足
        let reservation = OrderReservation(
            reservationID: UUID(),
            items: reservedItems,
            createdAt: createdDate,
            expiresAt: expiresDate
        )
        insertReservation(reservation)
        
        print("--- 库存充足 ---")
        return OrderReservationResponse(
            isSuccess: true,
            reservationID: reservation.reservationID,
            insufficientItems: []
        )
    }
    
    /// 确认订单：凭 reservationID，扣减菜品库存，删除预留记录
    func confirmOrder(reservationID: UUID) -> OrderConfirmResponse {
        cleanupExpiredReservation() // 清过期失效的预留
        
        guard let index = reservations.firstIndex(where: {
            $0.reservationID == reservationID
        }) else {
            return OrderConfirmResponse(
                isSuccess: false,
                message: "订单丢失，请联系现场服务人员。"
            )
        }
        
        let menuItems = reservations[index].items
        // 遍历菜单，扣减库存
        for menuItem in menuItems {
            guard let index = menu.firstIndex(where: {
                $0.id == menuItem.menuItemID
            }) else { continue }
            
            menu[index].stock -= menuItem.quantity
        }
        
        reservations.remove(at: index)
        return OrderConfirmResponse(isSuccess: true, message: "订单提交成功。")
    }
    
    /// 释放预留库存：凭 reservationID，删除预留记录（支付取消/失败手动调用）
    func releaseStock(reservationID: UUID) -> OrderReleaseResponse {
        cleanupExpiredReservation() // 清过期失效的预留
        
        guard let index = reservations.firstIndex(where: {
            $0.reservationID == reservationID
        }) else { // 删除预留记录失败
            return OrderReleaseResponse(
                isSuccess: false
            )
        }
        
        reservations.remove(at: index)
        return OrderReleaseResponse(isSuccess: true)
    }
    
    /// 内部定时任务：清理过期预留记录，归还库存（后台定时调用）
    private func cleanupExpiredReservation() {
        let lastedTime = dateProviding.now()
        print("lastedTime: \(lastedTime)")
        
        reservations.removeAll {
//            $0.expiresAt <= lastedTime
            
            print("reservation expiresAt: \($0.expiresAt)")
            return $0.expiresAt <= lastedTime
        }
    }
    
    /// reserveStock 内部插入预留记录（保持 reservations 升序）
    private func insertReservation(_ reservation: OrderReservation) {
        // 特殊：判空，直接插入
        if reservations.isEmpty {
            reservations.append(reservation)
            return
        }
        // 特殊：最后一条的 expiresAt <= 新纪录，追加尾部
        if let last = reservations.last,
           last.expiresAt <= reservation.expiresAt {
            reservations.append(reservation)
            return
        }
        
        // 反向找插入点
        let insertIndex: Int
        if let matchIndex = reservations.lastIndex(where: {
            $0.expiresAt <= reservation.expiresAt
        }) {
            insertIndex = matchIndex + 1
        } else {
            insertIndex = 0
        }
        
        // 插入
        reservations.insert(reservation, at: insertIndex)
    }
    
    /// 指定菜品当前已被预留的总数
    private func getReservedQuantity(for menuItemID: UUID) -> Int {
        var reservedQuantity: Int = 0
        
        for reservation in reservations {
            for item in reservation.items where item.menuItemID == menuItemID { // 处理同一条预留记录里面包含多条相同 menuItemID（正常不出现）
                reservedQuantity += item.quantity
            }
        }
        return reservedQuantity
    }
    
}
