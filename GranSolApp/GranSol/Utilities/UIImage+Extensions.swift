//
//  UIImage+Extensions.swift
import UIKit
import Accelerate

extension UIImage {
    /// 使用 vImage 和 unsafe 指针
    static func resizeWithvImage(_ data: Data, to size: CGSize) throws -> Self {
        guard let cgImage = UIImage(data: data)?.cgImage,
              let colorSpace = cgImage.colorSpace else {
            throw ResizeError.invalidImageOrColorSpace
        }
        
        var format = vImage_CGImageFormat(
            bitsPerComponent: UInt32(cgImage.bitsPerComponent),
            bitsPerPixel: UInt32(cgImage.bitsPerPixel),
            colorSpace: Unmanaged.passRetained(colorSpace),
            bitmapInfo: cgImage.bitmapInfo,
            version: 0,
            decode: nil,
            renderingIntent: cgImage.renderingIntent
        )
        
        var buffer = vImage_Buffer()
        vImageBuffer_InitWithCGImage(&buffer, &format, nil, cgImage, vImage_Flags(kvImageNoFlags))
        
        var destinationBuffer = try vImage_Buffer(width: Int(150), height: Int(250), bitsPerPixel: format.bitsPerPixel) // 使用了banner image 的尺寸
        
        defer { destinationBuffer.free() }
        
        _ = withUnsafePointer(to: buffer, { sourcePointer in
            vImageScale_ARGB8888(sourcePointer, &destinationBuffer, nil, vImage_Flags(kvImageNoFlags))
        })
        
        let destinationCGImage = vImageCreateCGImageFromBuffer(&buffer, &format, nil, nil, vImage_Flags(kvImageNoFlags), nil)
        
        guard let destinationCGImage else {
            throw ResizeError.failedToCreateImageWithVImage
        }
        
        return Self(cgImage: destinationCGImage.takeRetainedValue())
    }
}

enum ResizeError: Error, LocalizedError {
    /// 创建 UIImage 失败
    case uiImageCreationError
    /// 获取 cgImage 或 colorSpace 失败
    case invalidImageOrColorSpace
    /// vImage 创建 CGImage 失败
    case failedToCreateImageWithVImage
    
    var errorDescription: String? {
        switch self {
        case .uiImageCreationError:
            return "图片创建失败，数据无效"
        case .invalidImageOrColorSpace:
            return "图片无效或不支持的颜色空间"
        case .failedToCreateImageWithVImage:
            return "vImage 处理后无法生成有效图片，即图片缩放失败"
        }
    }
}
