//
//  ContentView.swift
//  GranSol
//
//  Created by Sanny on 2026/9/15.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var orderController: OrderController
    @Environment(\.apiFetching) private var apiClient
    @State var safeAreaInsets: EdgeInsets = .init()
    
    var body: some View {
        GeometryReader { proxy in
            NavigationStack {
                ZStack(alignment: .bottom) {
                    VStack(spacing: 0) {
                        MenuHeader()
                            .ignoresSafeArea(edges: [.top])
                        
                        MenuScreen(
                            viewModel: .init(fetcher: apiClient)
                        )
                    }
                    .environment(\.rootSafeAreaInsets, proxy.safeAreaInsets)
                    
                    OrderButton(
                        viewModel: .init(orderController: orderController)
                    )
                }
                .ignoresSafeArea(edges: [.vertical])
            }
        }
    }
}

#Preview("Local") {
    let orderController = OrderController()
    let apiClient = APIClientPlaceholder()
    
    ContentView()
        .environmentObject(orderController)
        .environment(\.apiFetching, apiClient)
}

#Preview("Network") {
    let orderController = OrderController()
    let apiClient = APIClient()
    
    ContentView()
        .environmentObject(orderController)
        .environment(\.apiFetching, apiClient)
}
