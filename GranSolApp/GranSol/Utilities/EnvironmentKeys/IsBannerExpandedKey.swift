//
//  IsBannerExpandedKey.swift
//  供 MenuScreen <-> MenuItemList 使用，MenuItemList 修改值以控制 MenuScreen 中折叠/展开 BannerCarouselList

import SwiftUI

private struct IsBannerExpandedKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(true)
}

extension EnvironmentValues {
    var isBannerExpanded: Binding<Bool> {
        get { self[IsBannerExpandedKey.self] }
        set { self[IsBannerExpandedKey.self] = newValue }
    }
}
