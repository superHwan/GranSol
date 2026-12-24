//
//  MenuScreen.ViewModel.swift
// 只初始化、持有子 VM，不侵入子 VM 内部属性，不改写子 VM 业务逻辑
import Combine
import RemoteData

extension MenuScreen {
    @MainActor
    class ViewModel: ObservableObject {
        let menuListVM: MenuList.ViewModel
        let bannerVM: BannerCarouselList.ViewModel
        
        typealias MBIFetching = MenuFetching & BannerFetching & ImageFetching
        
        init(fetcher: MBIFetching) {
            self.menuListVM = MenuList.ViewModel(menuFetching: fetcher)
            self.bannerVM = BannerCarouselList.ViewModel(bannerFetching: fetcher, imageFetching: fetcher)
        }
        
//        init(menuListVM: MenuList.ViewModel, bannerVM: BannerCarouselList.ViewModel) {
//            self.menuListVM = menuListVM
//            self.bannerVM = bannerVM
//        }
        
        // MARK: 获取对应的MenuItem，供跳转
        func resolveDestination(_ destination: BannerDestination) -> MenuItem? {
            guard case .success(let menuSections) = menuListVM.sections else {
                return nil
            }
            
            guard case .menuItem(let id) = destination else {
                return nil
            }
            
            let menuItems = menuSections.flatMap { $0.items }
            return menuItems.first {  $0.id == id }
        }
    }
}
