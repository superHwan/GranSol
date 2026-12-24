//
//  BannerItem.swift

import Foundation

struct BannerItem: Identifiable, Codable {
    let id: UUID
    let image: ImageFile
    let destination: BannerDestination
}

extension BannerItem: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
