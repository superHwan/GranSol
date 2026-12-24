//
//  RootSafeAreaInsetsKey.swift
// 全局屏幕安全区

import SwiftUI

private struct RootSafeAreaInsetsKey: EnvironmentKey {
    static let defaultValue: EdgeInsets = .init()
}

extension EnvironmentValues {
    var rootSafeAreaInsets: EdgeInsets {
        get { self[RootSafeAreaInsetsKey.self] }
        set { self[RootSafeAreaInsetsKey.self] = newValue }
    }
}
