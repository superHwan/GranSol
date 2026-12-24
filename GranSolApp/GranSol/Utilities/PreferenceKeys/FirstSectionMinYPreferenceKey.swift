//
//  FirstSectionMinYPreferenceKey.swift
//  供 MenuItemList 使用，用于获得基于自身坐标轴系的首个区域的 minY，以识别用户手势方向
import SwiftUI

@MainActor
struct FirstSectionMinYPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = .zero
    
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}
