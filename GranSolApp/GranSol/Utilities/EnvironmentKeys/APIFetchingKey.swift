//
//  APIFetchingKey.swift
//  实现真机传 APIClient、预览传 APIClientPlaceholder

import SwiftUI

private struct APIFetchingKey: EnvironmentKey {
    static let defaultValue: APIFetching = APIClientPlaceholder()
}

extension EnvironmentValues {
    var apiFetching: APIFetching {
        get { self[APIFetchingKey.self] }
        set { self[APIFetchingKey.self] = newValue }
    }
}
