import Vapor

struct BannerItem: Content {
    let id: UUID
    let image: ImageFile
    let destination: BannerDestination
}
