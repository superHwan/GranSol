//
//  VisibleSectionPreferenceKey.swift
// 供 MenuItemList 使用，用于识别标题 minY 位置
import SwiftUI

@MainActor
struct VisibleSectionPreferenceKey: PreferenceKey {
    static var defaultValue: [SectionFrame] = []
    
    static func reduce(value: inout [SectionFrame], nextValue: () -> [SectionFrame]) {
        value.append(contentsOf: nextValue())
    }
}
