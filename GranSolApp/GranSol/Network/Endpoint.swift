//
//  Endpoint.swift
// 指定 path 为后缀 和 请求返回类型（后续使用），生成 URLRequest

import Foundation

struct Endpoint<Response: Decodable> {
    let path: String
    let responseType = Response.self
    
    func urlRequest(with baseURL: URL) -> URLRequest {
        URLRequest(url: baseURL.appending(path: path))
    }
}
