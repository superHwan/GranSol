//
//  ImageFetchingSpy.swift

@testable import GranSol
import Foundation
import UIKit

class ImageFetchingSpy: ImageFetching {
    private(set) var receivedPath: String?
    
    func fetchImage(fromPath path: String) async throws -> Data {
        self.receivedPath = path
        
        return UIImage(systemName: "photo")!.jpegData(compressionQuality: 0.8)!
    }
}
