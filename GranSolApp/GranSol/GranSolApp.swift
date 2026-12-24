//
//  GranSolApp.swift
//  GranSol
//
//  Created by Sanny on 2026/9/15.
//

import SwiftUI

@main
struct GranSolApp: App {
    let orderController = OrderController()
    let apiClient = APIClient()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(orderController)
                .environment(\.apiFetching, apiClient)
        }
    }
}
