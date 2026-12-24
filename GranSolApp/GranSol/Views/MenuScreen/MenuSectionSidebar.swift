//
//  MenuSectionSidebar.swift
/*
 1. 超过指定距离-最后一个元素相对居中：newGeo.containerSize.height / count，如果要包含安全区，使用 newGeo.visibleRect.height
 2. 当拖动距离超过最后一个元素居中时，回弹回最后一个元素居中的：ctx.geometry.containerSize.height / count 或使用 id
 3. 屏幕高度：containerSize
 注意：当灰线的frame增大后，由于 .scrollPosition($position, anchor: .center) 要居中，故相对可向上移动的距离增大，故 offsetY 会增大，如灰线从1.2倍变1.5倍，y轴移动距离从149->162
 */

import SwiftUI

struct MenuSectionSidebar: View {
    @ObservedObject var viewModel: MenuList.ViewModel
    let menuSections: [MenuSection]
    
    @State private var shouldScrollBack = false
    @State private var offsetY: CGFloat = 0
    @State private var containerHeight: CGFloat = 0
    
    @State private var position = ScrollPosition(idType: MenuSection.self)
    
    private let power = 1.5
    
    var count: Int {
        menuSections.count
    }
    
    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                ZStack(alignment: .topTrailing) {
                    Rectangle().frame(width: 1).foregroundStyle(.gray)
                        .frame(height: power * proxy.frame(in: .global).height)
                    
                    VStack {
                        ForEach(menuSections) { menuSection in
                            HStack {
                                Button {
                                    viewModel.selectedBySidebar(menuSection) // 选中
                                    position = ScrollPosition(id: menuSection) // 滑动
                                } label: {
                                    VStack {
                                        // 此处可增加菜品状态，如买一送一/优惠
                                        
                                        Text(menuSection.category.displayName)
                                            .foregroundStyle(
                                                
                                                viewModel.selectedMenuSection == menuSection
                                                ? .black
                                                : .gray
                                            )
                                    }
                                }
                                
                                Spacer()
                                
                                if viewModel.selectedMenuSection == menuSection {
                                    Rectangle().frame(width: 1).foregroundStyle(.black)
                                }
                            }
                            .id(menuSection)
                            .frame(maxHeight: (proxy.frame(in: .global).height * 0.75) / CGFloat(count))
                        }
                        
                        Spacer()
                    }
                    .scrollTargetLayout()
                    .frame(height: power * proxy.frame(in: .global).height)
                }
            }
            .frame(width: 100)
            .scrollIndicators(.hidden)
            .scrollPosition($position, anchor: .center)
            .animation(.linear, value: position)
            .onScrollPhaseChange { oldPhase, newPhase, ctx in
                if newPhase == .idle, shouldScrollBack {
                    shouldScrollBack = false
                    
                    // 回弹目标位置
                    position = ScrollPosition(id: menuSections[count - 1])
                    
//                    position = ScrollPosition(y: ctx.geometry.containerSize.height / CGFloat(count))
                }
            }
            .onScrollGeometryChange(for: ScrollGeometry.self) { geo in
                geo
            } action: { oldGeo, newGeo in
                offsetY = newGeo.contentOffset.y
                containerHeight = newGeo.containerSize.height
                
                // position赋值放在这里，则无法下滑，一超过就自动回弹
                if offsetY > (containerHeight * power / CGFloat(count)) {
                    shouldScrollBack = true
                }
            }
            .onChange(of: viewModel.selectedMenuSection) { oldValue, newValue in // 与 MenuItemList 同步
                guard let newSection = newValue else { return }
                position = ScrollPosition(id: newSection)
            }
        }
    }
}

#Preview {
    let viewModel = MenuList.ViewModel(menuFetching: APIClientPlaceholder())
    
    MenuSectionSidebar(
        viewModel: viewModel,
        menuSections: MenuSection.previewSections
    )
    .task {
        viewModel.selectedBySidebar(MenuSection.previewSections[0])
    }
}
