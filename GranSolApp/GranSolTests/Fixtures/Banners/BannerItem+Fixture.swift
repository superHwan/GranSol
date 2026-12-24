//
//  BannerItem+Fixture.swift

@testable import GranSol
import Foundation

extension BannerItem {
    static func fixture(
        id: UUID = UUID(),
        image: ImageFile = .fixture(),
        destination: BannerDestination = .menuItem(id: MenuItem.fixture().id)
    ) -> BannerItem {
        BannerItem(
            id: id,
            image: image,
            destination: destination
        )
    }
}
