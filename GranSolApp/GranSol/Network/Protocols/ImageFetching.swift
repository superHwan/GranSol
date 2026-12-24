//
//  ImageFetching.swift
import UIKit

protocol ImageFetching {
    func fetchImage(fromPath path: String) async throws -> Data
}
