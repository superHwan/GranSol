//
//  MenuItemList.swift
/*
 1. 当分区名（标题） minY = 0，则表示进入新区域，更新选中的分区（selectedMenuSection）
 2. 手动下滑，更新轮播图的状态（折叠/展开）
 3. 由 MenuSectionSideBar 触发的强制跳转，不更新轮播图状态
 
 wasAtTop 判断，即 contentOffset.y 的值：
 受父容器.ignoresSafeArea(edges: [.vertical]) 和 上下方有无其他视图影响
 a. 以上均无， contentInsets.top = 62，contentOffset.y = -62
 b. 其他组合， contentInsets.top = 0.0，contentOffset.y = 0.0
 
 不足：
 1. MenuSectionSideBar 切换到首个元素后，希望首次下滑就能展开轮播图，当前为两次下滑才能展开（第一次下滑判断方向为down，第二次展开）
 */

import SwiftUI

struct MenuItemList: View {
    @ObservedObject var viewModel: MenuList.ViewModel
    let menuSections: [MenuSection]
    
    @State private var position = ScrollPosition(idType: MenuSection.self)
    
    // 轮播图的折叠/展开
    @Environment(\.isBannerExpanded) private var isBannerExpanded
    @State private var oldContentOffsetY: CGFloat = .zero // 上一轮idle状态下，第一个分区的y轴位移
    @State private var newContentOffsetY: CGFloat = .zero // 当前，第一个分区的y轴位移
    @State var direction = ScrollDirection.none // 内容移动方向
    @State private var wasAtTop = true // 上一帧是否已经处于顶部
    private let contentScrollTopEpsilon: CGFloat = 0.5 // 误差判断，内容是否到达容器顶部（一般无误差）
    
    var body: some View {
        ScrollView {
            ForEach(menuSections) { section in
                VStack(alignment: .leading) {
                    Text(section.category.displayName)
                        .font(.largeTitle.bold())
                        .frame(height: 50)
                        .background(
                            GeometryReader { proxy in
                                Color.clear
                                    .preference(
                                        key: VisibleSectionPreferenceKey.self,
                                        value: [SectionFrame(section: section, minY: proxy.frame(in: .named("menuItemList")).minY)]
                                    )
//                                let _ = print("\(section.category.displayName) minY = \(proxy.frame(in: .named("menuItemList")).minY)")
                            }
                        )
                        .foregroundStyle(viewModel.selectedMenuSection == section ? .red : .black)
                    
                    ForEach(section.items) { menuItem in
                        MenuRow(
                            viewModel: .init(item: menuItem)
                        )
                        .padding(.horizontal, 10)
                        .padding(.vertical, 20)
                    }
                }
                .id(section)
                .scrollTargetLayout()
            }
        }
        .coordinateSpace(.named("menuItemList"))
        .frame(maxWidth: .infinity)
        .scrollPosition($position, anchor: .top)
        .animation(.linear, value: position)
        .onPreferenceChange(VisibleSectionPreferenceKey.self) { frames in
            // 1. 由点击侧边栏触发的强制跳转
            guard !viewModel.isForcedScrolling else { return }
            
            // 2. 滑动获得新分区：进入/经过顶部[0, 40]区域，且同一时间只有一个对象满足
            guard let topSection = frames.first(where: { sectionFrame in
                sectionFrame.minY >= 0 && sectionFrame.minY <= 40
            }) else { return }
            
            // 赋值
            viewModel.selectedByAutoTrack(topSection.section) // 选中
        }
        .onChange(of: viewModel.selectedMenuSection) { oldValue, newValue in  // 与 MenuSectionSideBar 同步
            guard let newSection = newValue else { return }
            
            position = ScrollPosition(id: newSection)
        }
        .onScrollGeometryChange(for: ScrollGeometry.self, of: { geo in // 更新当前移动位置 和 首个元素是否已触顶
            geo
        }, action: { _, geo in
            wasAtTop = geo.contentOffset.y + geo.contentInsets.top <= contentScrollTopEpsilon // 正常为0，此处使用接受误差
            newContentOffsetY = geo.contentOffset.y
        })
        .onScrollPhaseChange({ _, newPhase in
            guard newPhase == .idle else { return } // 滚动静止时判断
            
            if viewModel.isForcedScrolling { // 由 MenuSectionSideBar 触发的强制跳转结束
                viewModel.finishForcedScroll()
                return // 直接退出，仅更新当前位置和wasAtTop，不更新旧位移
            }
            
            // 轮播图的展开/折叠
            if wasAtTop, direction == .down { // 规则二：已到达顶部，且再次向下拖拽，就展开
                isBannerExpanded.wrappedValue = true
            }
            // 规则三：滑回顶部、停在顶部，不修改状态
            
            // 判断方向
            if oldContentOffsetY < newContentOffsetY { // content up
                direction = .up
                
            } else if oldContentOffsetY > newContentOffsetY { // content down 400->100, -80 -> -62
                direction = .down
            }
            
            if direction == .up { // 规则一： 只要上滑，就折叠
                isBannerExpanded.wrappedValue = false
            }
            
            // 更新位移
            oldContentOffsetY = newContentOffsetY
        })
    }
}

#Preview {
    MenuItemList(
        viewModel: .init(
            menuFetching: APIClientPlaceholder()
        ),
        menuSections: MenuSection.previewSections
    )
    .environment(\.isBannerExpanded, .constant(true))
    .environmentObject(OrderController())
}
