import Foundation
import Vapor

/// 图片数据缓存区
actor ImageCacheService {
    static let shared = ImageCacheService()
    
    let images: [ImageFile]
    /// 序号与对应的图片数据
    private var cache = [Int : Data]()
    
    // 缓存数据
    private init() {
        let pairs = ImageDataContainer.emojis.enumerated().map { pair in
            let data = ImageDataContainer.image(nr: pair.offset)
            return (pair.offset, pair.element, data)
        }
        
        self.images = pairs.map {
            ImageFile(nr: $0.0, name: $0.1)
        }
        
        for p in pairs {
            self.cache[p.0] = p.2
        }
    }
    
    func getImageData(for nr: Int) -> Data {
        cache[nr] ?? Data()
    }
}
