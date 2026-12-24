// 后续可替换为外界传入的图片数据，而非使用本地图片
// 由于未知如何读取 Public 文件夹内的图片数据，故自行绘制
import Foundation
import Vapor
import SwiftUI

enum ImageDataContainer: String, CaseIterable {
    case 🍎 = "🍎", 🍐 = "🍐", 🍊 = "🍊", 🍋 = "🍋", 🍋‍🟩 = "🍋‍🟩", 🍉 = "🍉"
    
    static let emojis = ["🍎", "🍐", "🍊", "🍋", "🍋‍🟩", "🍉"]
    
    /// emojis 添加渐变背景后形成的 png 图片格式的数据
    static func image(nr: Int) -> Data {
        // FEF9D7, D299C2
        let reds: [NSColor] = [NSColor(red: 0.996, green: 0.976, blue: 0.843, alpha: 1),
                               NSColor(red: 0.824, green: 0.6, blue: 0.761, alpha: 1)]
        // A93a5cf, E4EFE9
        let blues: [NSColor] = [NSColor(red: 0.576, green: 0.647, blue: 0.812, alpha: 1),
                               NSColor(red: 0.894, green: 0.937, blue: 0.914, alpha: 1)]
        // C1DFC4, DEECDD
        let greens: [NSColor] = [NSColor(red: 0.757, green: 0.875, blue: 0.769, alpha: 1),
                               NSColor(red: 0.871, green: 0.925, blue: 0.867, alpha: 1)]
        let gradientColors: [NSColor]
        
        // 只提供三种渐变，故 % 3
        switch nr % 3 {
        case 0:
            gradientColors = reds
        case 1:
            gradientColors = blues
        case 2:
            gradientColors = greens
        default:
            fatalError("Impossible")
        }
        
        // 线性渐变上绘制 emoji
        let image = NSImage(
            gradientColors: gradientColors,
            imageSize: .init(width: 360, height: 650),
            emoji: emojis[nr],
            emojiPlace: NSPoint(x: 70, y: 250))
        
        let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)!
        let bitmapRep = NSBitmapImageRep(cgImage: cgImage) // 使用位图渲染 cgImage
        let pngData = bitmapRep.representation(using: .png, properties: [:])!
        return pngData
    }
    
    var destination: BannerDestination {
        switch self {
        case .🍎:
            return BannerDestination.menuItem(id: sampleMenu[0].id)
        case .🍐:
            return BannerDestination.menuItem(id: sampleMenu[1].id)
        case .🍊:
            return BannerDestination.menuItem(id: sampleMenu[2].id)
        case .🍋:
            return BannerDestination.menuItem(id: sampleMenu[3].id)
        case .🍋‍🟩:
            return BannerDestination.menuItem(id: sampleMenu[4].id)
        case .🍉:
            return BannerDestination.menuItem(id: sampleMenu[5].id)
        }
    }
}
