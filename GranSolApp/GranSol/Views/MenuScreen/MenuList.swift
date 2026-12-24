//
//  MenuList.swift

import SwiftUI
import RemoteData

struct MenuList: View {
    @EnvironmentObject private var orderController: OrderController
    
    @ObservedObject private(set) var viewModel: ViewModel
    
    var body: some View {
        Group {
            switch viewModel.sections {
            case .success(let menuSections):
                HStack(alignment: .top, spacing: 20) {
                    MenuSectionSidebar(
                        viewModel: viewModel,
                        menuSections: menuSections
                    )
                    .containerRelativeFrame(.horizontal, { width, _ in
                        width * 0.25
                    })
                    MenuItemList(
                        viewModel: viewModel,
                        menuSections: menuSections
                    )
                }
                .task {
                    viewModel.selectInitialSection(menuSections[0]) // 选择首个元素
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
            if case .notAsked = viewModel.sections {
                viewModel.loadMenu()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview("Local") {
    NavigationStack {
        MenuList(viewModel: .init(
            menuFetching: APIClientPlaceholder()
        ))
    }
    .environmentObject(OrderController())
    .environment(\.isBannerExpanded, .constant(true))
}

#Preview("Network") {
    NavigationStack {
        MenuList(viewModel: .init(
            menuFetching: APIClient()
        ))
    }
    .environmentObject(OrderController())
    .environment(\.isBannerExpanded, .constant(true))
}
