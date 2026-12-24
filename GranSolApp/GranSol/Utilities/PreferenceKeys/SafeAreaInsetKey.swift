//
//  SafeAreaInsetKey.swift
import SwiftUI

@MainActor
struct SafeAreaInsetKey: PreferenceKey {
    static var defaultValue = EdgeInsets()
    
    static func reduce(value: inout EdgeInsets, nextValue: () -> EdgeInsets) {
        value = nextValue()
    }
}
