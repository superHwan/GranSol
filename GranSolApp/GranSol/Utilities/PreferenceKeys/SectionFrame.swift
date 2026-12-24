//
//  SectionFrame.swift
// 供 MenuItemList 使用，用于记录标题（分区）和 minY

import Foundation

struct SectionFrame: Equatable {
    let section: MenuSection
    var minY: CGFloat
}
