//
//  ImageFile+Fixture.swift

@testable import GranSol
import Foundation

extension ImageFile {
    static func fixture(
        id: UUID = UUID(),
        name: String = "an image name",
        url: String = "a image url"
    ) -> ImageFile {
        ImageFile(id: id, name: name, url: url)
    }
}
