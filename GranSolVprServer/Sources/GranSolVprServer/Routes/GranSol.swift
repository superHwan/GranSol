import Vapor
import Foundation
import NIOFoundationEssentialsCompat

struct GranSol {
    static let iCacheService = ImageCacheService.shared
    
    static func routes(_ app: Application) throws {
        // 全局共享状态
        let menuStore = MenuStore(menu: sampleMenu)
        
        // gransol/menu_response
        // 服务端向客户端：发送完整菜单
        app.get("gransol", "menu_response") { request in
            sampleMenu
        }
        
        // gransol/dish_of_the_day
        // 服务端向客户端：发送当天推荐的单个菜品
        app.get("gransol", "dish_of_the_day") { request in
            dishOfTheDay
        }
        
        // gransol/reserve_stock
        // 预占库存：客户端向服务端发送订单，服务端确认库存是否充足，充足则占用，不足则返回库存不足菜品
        app.post("gransol", "reserve_stock") { req -> OrderReservationResponse in
            print("reserve_stock start")
            let submission = try req.content.decode(OrderSubmission.self)
            print("submission = \(submission.items)")
            return await menuStore.reserveStock(for: submission)
        }
        
        // gransol/confirm_order
        // 支付成功，扣减库存
        app.post("gransol", "confirm_order") { req -> OrderConfirmResponse in
            print("req.content = \(req.content)")
            let confirmReq = try req.content.decode(ConfirmOrderRequest.self)
            return await menuStore.confirmOrder(reservationID: confirmReq.reservationID)
        }
        
        // gransol/release_stock
        // 支付取消/失败，释放库存
        app.post("gransol", "release_stock") { req -> OrderReleaseResponse in
            let releaseReq = try req.content.decode(ConfirmOrderRequest.self)
            return await menuStore.releaseStock(reservationID: releaseReq.reservationID)
        }
        
        // gransol/banners
        // 横幅
        app.get("gransol", "banners") { request in
            let data: [BannerItem] = ImageDataContainer.allCases.enumerated().map { pair -> BannerItem in
                BannerItem(
                    id: UUID(),
                    image: ImageFile(nr: pair.offset, name: pair.element.rawValue), // 索引位 + emoji符号
                    destination: pair.element.destination
                )
            }
            let responseData = try! JSONEncoder().encode(data)
            return Response(body: .init(data: responseData))
        }
        
        // gransol/image
        // 图片
        app.get("gransol", "image") { request -> Response in
            guard let number = try? request.query.decode(Int.self),
                  number < iCacheService.images.count else {
                print("图片数据获取失败")
                let responseData = try! JSONSerialization.data(
                    withJSONObject: ["Error" : "File Not Found"],
                    options: .prettyPrinted)
                return Response(body: .init(data: responseData))
            }
            
            let imgData = await iCacheService.getImageData(for: number) // actor 上使用，确保安全
            let response = Response(status: .ok, body: .init(data: imgData))
            response.headers.add(name: .contentType, value: "applicaiton/octet-stream")
            response.headers.add(name: .contentDisposition, value: "filename=\"\(number).tiff\"")
            return response
        }
    }
}
