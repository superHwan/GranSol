//
//  APIFetching.swift
//  集合体，达到真机使用 APIClient、预览用 APIClientPlaceholder
//  供environment<V>(_ keyPath: WritableKeyPath<EnvironmentValues, V>, _ value: V) 使用

protocol APIFetching: Sendable, MenuFetching, MenuItemFetching, StockReserving, BannerFetching, ImageFetching { }
