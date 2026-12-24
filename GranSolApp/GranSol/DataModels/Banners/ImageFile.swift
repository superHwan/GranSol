//
//  ImageFile.swift

import Foundation

struct ImageFile: Identifiable {
    let id: UUID
    let name: String
    let url: String // 样式：/image?8
}

extension ImageFile: Codable, Hashable {}
