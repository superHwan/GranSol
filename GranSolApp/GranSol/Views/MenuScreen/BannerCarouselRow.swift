//
//  BannerCarouselRow.swift

import SwiftUI

struct BannerCarouselRow: View {
    @EnvironmentObject private var orderController: OrderController
    
    let bannerItem: BannerItem
    let viewModel: BannerCarouselList.ViewModel
    let onBannerTap: () -> Void
    @State private var targetMenuItem: MenuItem?
    
    @State private var uiImage: UIImage?
    @State private var failedToLoad = false
    
    @State private var isRefreshing = false // 启动刷新动画
    @State private var rotationDegrees = 0.0
    
    var body: some View {
        Button {
            onBannerTap()
        } label: {
            Rectangle()
                .stroke()
                .foregroundStyle(.gray.opacity(0.1))
                .frame(width: AppConstants.ImageSize.bannerWidth, height: AppConstants.ImageSize.bannerHeight) // 可修改为据屏幕进行动态计算
                .overlay {
                    if let uiImage {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: AppConstants.ImageSize.bannerWidth, height: AppConstants.ImageSize.bannerHeight) // 可修改为根据屏幕进行动态计算
                    } else {
                        Button {
                            withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                                isRefreshing.toggle()
                                rotationDegrees = 360.0
                            }
                            Task {
                                do {
                                    try await Task.sleep(for: .milliseconds(2000))
                                    uiImage = try await viewModel.fetchImage(fromPath: bannerItem.image.url)
                                    
                                    failedToLoad = false
                                } catch {
                                    failedToLoad = true
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 50)
                                .foregroundStyle(.black)
                                .rotationEffect(.degrees(rotationDegrees))
                        }
                    }
                }
        }
        .task {
            guard uiImage == nil else { return }
            do {
                uiImage = try await viewModel.fetchImage(fromPath: bannerItem.image.url)
            } catch {
                failedToLoad = true
            }
        }
    }
}

#Preview("Local") {
    let apiClientPlaceholder = APIClientPlaceholder()
    
    VStack {
        HStack {
            BannerCarouselRow(
                bannerItem: BannerItem.previewBanners[0],
                viewModel: .init(
                    bannerFetching: apiClientPlaceholder, imageFetching: apiClientPlaceholder
                ),
                onBannerTap: { print("banner tapped")}
            )
            BannerCarouselRow(
                bannerItem: BannerItem.previewBanners[0],
                viewModel: .init(
                    bannerFetching: apiClientPlaceholder, imageFetching: apiClientPlaceholder
                ),
                onBannerTap: { print("banner tapped")}
            )
        }
        
        Spacer()
    }
    .environmentObject(OrderController())
}

#Preview("Network") {
    let apiClient = APIClient()
    
    BannerCarouselRow(
        bannerItem: BannerItem.previewBanners[0],
        viewModel: .init(
            bannerFetching: apiClient, imageFetching: apiClient
        ),
        onBannerTap: { print("banner tapped")}
    )
    .environmentObject(OrderController())
}
