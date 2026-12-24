// 轮播图

import SwiftUI
import RemoteData

struct BannerCarouselList: View {
    @EnvironmentObject private var orderController: OrderController
    @ObservedObject var viewModel: ViewModel
    
    @State private var scrollPosition: UUID?
    @State private var isDragging = false
    
    @State private var autoScrollTask: Task<Void, Never>?
    @State private var hasInitialized: Bool = false // 首次初始化，scrollPosition 赋值用
    
    var resolveDestination: (BannerDestination) -> MenuItem? // 解析 BannerItem 指向的 MenuItem
    
    var body: some View {
        Group {
            switch viewModel.banners {
            case .success(let bannerItems):
                ScrollView(.horizontal) {
                    HStack(spacing: 30) {
                        ForEach(bannerItems) { bannerItem in
                            BannerCarouselRow(
                                bannerItem: bannerItem,
                                viewModel: viewModel,
                                onBannerTap: {
                                    viewModel.setTargetMenuItem(
                                        from: bannerItem.destination,
                                        resolve: resolveDestination
                                    )
                                }
                            )
                            .id(bannerItem.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, 30)
                .scrollPosition(id: $scrollPosition)
                .onScrollPhaseChange { oldPhase, newPhase in
                    isDragging = newPhase == .interacting // 用户手动拖拽
                }
                .onAppear {
                    startAutoScroll()
                }
                .onDisappear {
                    autoScrollTask?.cancel()
                }
                .onChange(of: isDragging) { _, newValue in
                    if newValue == false {
                        startAutoScroll()
                    }
                }
            case .failure(let error):
                VStack {
                    Text("An error occured:")
                    Text(error.localizedDescription)
                    
                    Button("Retry", action: viewModel.retry)
                }
            default:
                // Because we start the request when the screen loads, the user will never be left in
                // the .notAsked state, so we can group it with the .loading state.
                Text("Loading")
            }
        }
        .task {
            // 避免重复计算
            if case .notAsked = viewModel.banners {
                viewModel.loadBanners()
            }
        }
        .navigationDestination(item: $viewModel.targetMenuItem) { item in
            MenuItemDetail(viewModel: .init(item: item, orderController: orderController))
        }
    }
    
    
    func startAutoScroll() {
        autoScrollTask?.cancel() // 取消可能存在的任务，保持单一任务
        
        autoScrollTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1)) // 1个/s
                guard !isDragging else { continue }
                
                // 情景1：首次启动
                if !hasInitialized {
                    guard case .success(let bannerItems) = viewModel.banners,
                          !bannerItems.isEmpty else {
                        return
                    }
                    scrollPosition = bannerItems[0].id
                    hasInitialized = true
                    
                    continue
                }
                
                // 情景2：非首次启动
                guard let nextId = viewModel.nextBannerId(after: scrollPosition) else {
                    continue
                }
                
                await MainActor.run {
                    withAnimation(.linear) {
                        scrollPosition = nextId
                    }
                }
            }
        }
    }
}

#Preview("Local") {
    let apiClientPlaceholder = APIClientPlaceholder()
    
    NavigationStack {
        BannerCarouselList(
            viewModel: .init(bannerFetching: apiClientPlaceholder,imageFetching: apiClientPlaceholder),
            resolveDestination: {_ in MenuItem.previewSampleMain}
        )
            .environment(\.apiFetching, apiClientPlaceholder)
            .environmentObject(OrderController())
    }
}

#Preview("Network") {
    let apiClient = APIClient()
    
    NavigationStack {
        BannerCarouselList(
            viewModel: .init(bannerFetching: apiClient, imageFetching: apiClient),
            resolveDestination: {_ in MenuItem.previewSampleMain}
        )
            .environment(\.apiFetching, apiClient)
            .environmentObject(OrderController())
    }
}
