//
//  ImageFetchingDummy.swift

@testable import GranSol
import Foundation
import UIKit

@MainActor
class ImageFetchingDummy: ImageFetching {
    func fetchImage(fromPath path: String) async throws -> Data {
        return UIImage(systemName: "photo")!.jpegData(compressionQuality: 0.8)!
    }
}
