//
//  MenuList.ViewModel.swift
import RemoteData
import Combine
import Foundation
import SwiftUI

extension MenuList {
    @MainActor
    class ViewModel: ObservableObject {
        @Published
        private(set) var sections: RemoteData<[MenuSection], Error> = .notAsked
        
        private var fetchTask: Task<Void, Never>? // 持有网络请求任务，避免多个并发请求同时跑（视图持有时，会出现）
        
        private let menuFetching: MenuFetching
        private let menuGrouping: ([MenuItem]) -> [MenuSection]
        
        // MenuSectionSideBar 与 MenuItemList 互通的选中项目
        @Published private(set) var selectedMenuSection: MenuSection?
        @Published private(set) var selectionSource: SelectionSource = .autoTrack // 来源
        @Published private(set) var isForcedScrolling = false // 强制跳转
        
        private var hasInitialized: Bool = false // 辅助 task 不覆盖状态
        
        init(menuFetching: MenuFetching,
             menuGrouping: @escaping ([MenuItem]) -> [MenuSection] = groupMenuByCategory
        ) {
            self.menuFetching = menuFetching
            self.menuGrouping = menuGrouping
        }
        
        private func fetchMenu() async throws {
            // Set the state to `.loading` before starting a fetch
            sections = .loading
            
            let items = try await menuGrouping(menuFetching.fetchMenu())
            sections = .success(items)
        }
        
        func loadMenu() {
            fetchTask?.cancel() // 取消正在跑的旧请求，保证最多一个请求
            
            fetchTask = Task { [weak self] in
                guard let self else { return }
                
                // Record the prior state before next fetching
                let priorState = self.sections
                
                do {
                    try await fetchMenu()
                }
                catch is CancellationError { // Task cancelled (page dismissal or refresh interrupted)
                    sections = priorState // Restore state to pre-fetch value
                    return
                }
                catch {
                    sections = .failure(error)
                }
            }
        }
        
        func retry() {
            loadMenu()
        }
        
        deinit {
            fetchTask?.cancel()
        }
        
        /// 侧边栏点击，主动跳转
        func selectedBySidebar(_ section: MenuSection) {
            selectedMenuSection = section
            selectionSource = .sidebarTap
            isForcedScrolling = true
        }
        
        /// 菜品列表滚动，被动追踪入口
        func selectedByAutoTrack(_ section: MenuSection) {
            // 正在侧边跳转锁定，禁止覆盖
            guard selectionSource != .sidebarTap else { return }
            
            // onPreferenceChange 高频回调，避免重复赋值
            guard selectedMenuSection != section else { return }
            
            selectedMenuSection = section
            selectionSource = .autoTrack
        }
        
        func finishForcedScroll() {
            // 由 MenuSectionSideBar 触发的强制跳转结束
            isForcedScrolling = false
            selectionSource = .autoTrack
        }
        
        /// 初始化选中、滑动位置
        func selectInitialSection(_ section: MenuSection) {
            guard !hasInitialized else { return }
            
            selectedMenuSection = section
            
            hasInitialized = true
        }
        
        #if DEBUG
        func setSectionsForTesting(_ value: RemoteData<[MenuSection], Error>) {
            self.sections = value
        }
        #endif
    }
}

enum SelectionSource: Equatable {
    /// 用户手动点击侧边栏（高优先级，MenuSectionSidebar）
    case sidebarTap
    /// 滑动菜品列表（低优先级，MenuItemList）
    case autoTrack
}
