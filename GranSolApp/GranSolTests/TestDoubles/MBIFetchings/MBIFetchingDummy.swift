//
//  MBIFetchingDummy.swift

@testable import GranSol
import Foundation
import UIKit

class MBIFetchingDummy: MenuFetching, BannerFetching, ImageFetching {
    
    func fetchMenu() async throws -> [MenuItem] {
        return []
    }
    
    func fetchBanners() async throws -> [BannerItem] {
        return []
    }
    
    func fetchImage(fromPath path: String) async throws -> Data {
        return UIImage(systemName: "photo")!.jpegData(compressionQuality: 0.8)!
    }
}
