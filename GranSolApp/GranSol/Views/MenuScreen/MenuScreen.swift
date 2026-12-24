//
//  MenuScreen.swift

import SwiftUI
import Combine

struct MenuScreen: View {
    @Environment(\.apiFetching) private var apiClient
    @EnvironmentObject private var orderController: OrderController
    
    @StateObject var viewModel: ViewModel
    @State private var isBannerExpanded = true
    
    var body: some View {
        VStack(spacing: 20) {
            if isBannerExpanded {
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(AppConstants.BackgroundColor.headerBackground)
                        .containerRelativeFrame(.vertical) { height, _ in
                            return height / 12
                        }
                    
                    BannerCarouselList(
                        viewModel: viewModel.bannerVM,
                        resolveDestination: viewModel.resolveDestination(_:)
                    )
                }
                .transition(
                    .asymmetric(
                        insertion: .push(from: .top).combined(with: .opacity),
                        removal: .push(from: .bottom).combined(with: .opacity)
                    )
                )
            }
            
            Spacer(minLength: 20)
            
            MenuList(viewModel: viewModel.menuListVM)
        }
        .environment(\.isBannerExpanded, $isBannerExpanded)
        .animation(.linear(duration: 1), value: isBannerExpanded)
    }
}

#Preview("Local") {
    let apiClientPlaceholder = APIClientPlaceholder()
    
    NavigationStack {
        MenuScreen(viewModel: .init(fetcher: apiClientPlaceholder))
//            .ignoresSafeArea(edges: [.vertical])
            .environmentObject(OrderController())
            .environment(\.apiFetching, apiClientPlaceholder)
            .environment(\.rootSafeAreaInsets, EdgeInsets.iPhone17ProSafeAreaInsets)
    }
}
#Preview("Network") {
    let apiClient = APIClient()
    var safeAreaInsets: EdgeInsets = .init()
    
    NavigationStack {
        MenuScreen(viewModel: .init(fetcher: apiClient))
            .environmentObject(OrderController())
            .environment(\.apiFetching, apiClient)
            .environment(\.rootSafeAreaInsets, EdgeInsets.iPhone17ProSafeAreaInsets) // iPhone 17 Pro
    }
}
