//
//  BannerDestination.swift
import Foundation

// 跳转的目标
enum BannerDestination: Codable {
    case menuItem(id: UUID)
}

extension BannerDestination: Hashable {}
