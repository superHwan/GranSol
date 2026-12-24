//
//  BannerItem+Preview.swift
import Foundation

extension BannerItem {
    static let previewBanners: [BannerItem] = [
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image1", url: "/image?0"),
                   destination: BannerDestination.menuItem(id: sampleMenu[0].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image2", url: "/image?1"),
                   destination: BannerDestination.menuItem(id: sampleMenu[1].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image3", url: "/image?2"),
                   destination: BannerDestination.menuItem(id: sampleMenu[2].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image4", url: "/image?3"),
                   destination: BannerDestination.menuItem(id: sampleMenu[3].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image5", url: "/image?4"),
                   destination: BannerDestination.menuItem(id: sampleMenu[4].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image1", url: "/image?0"),
                   destination: BannerDestination.menuItem(id: sampleMenu[0].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image1", url: "/image?0"),
                   destination: BannerDestination.menuItem(id: sampleMenu[0].id)),
        BannerItem(id: UUID(),
                   image: ImageFile(id: UUID(), name: "image1", url: "/image?0"),
                   destination: BannerDestination.menuItem(id: sampleMenu[0].id)),
    ]
}
