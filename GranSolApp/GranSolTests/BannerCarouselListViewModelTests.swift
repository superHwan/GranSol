//
//  BannerCarouselListViewModelTests.swift

@testable import GranSol
import Testing
import RemoteData
import Combine
import UIKit

@MainActor
struct BannerCarouselListViewModelTests {
    // MARK: State
    @Test func `before fetching starts publishes .notAsked`() async throws {
        // Arrange the inputs: fetching(dummy)
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        // Act: instantiate the SUT
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        // Assert the sections is .notAsked
        guard case .notAsked = viewModel.banners else {
            Issue.record("Expected .notAsked, got \(viewModel.banners)")
            return
        }
    }
    
    @Test func `when fetching succeeds publishes .success`() async throws {
        // Assert the inputs: BannerFetching(Stub(success)), ImageFetching(dummy) and instantiate the SUT
        let imageFetchingDummy = ImageFetchingDummy()
        let expectedBannerItems: [BannerItem] = [.fixture()]
        let bannerFetchingStub = BannerFetchingStub(
            returning: .success(expectedBannerItems)
        )
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingStub,
            imageFetching: imageFetchingDummy
        )
        
        // Act by calling the loadBanners
        viewModel.loadBanners()
        
        // 自旋轮询：反复读取viewModel，阻止ARC回收；直到success / 超时
        let maxWait = Duration.milliseconds(500)
        let start = ContinuousClock().now
        while ContinuousClock().now - start < maxWait {
            if case .success(_) = viewModel.banners {
                break
            }
            await Task.yield()
        }
        
        // Assert banners is success
        guard case .success(let received) = viewModel.banners else {
            Issue.record("Expected .success(_), got \(viewModel.banners)")
            return
        }
        // Assert the received value is the given one
        #expect(received == expectedBannerItems)
    }
    
    @Test func `when fetching fails publishes .fail`() async throws {
        // Assert the inputs: BannerFetching(Stub(failure)), ImageFetching(dummy) and instantiate the SUT
        let imageFetchingDummy = ImageFetchingDummy()
        let expectedError = TestError(id: 1)
        let bannerFetchingStub = BannerFetchingStub(
            returning: .failure(expectedError)
        )
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingStub,
            imageFetching: imageFetchingDummy
        )
        
        // Act by calling the loadBanners
        viewModel.loadBanners()
        
        // 自旋轮询：反复读取viewModel，阻止ARC回收；直到failure / 超时
        let maxWait = Duration.milliseconds(500)
        let start = ContinuousClock().now
        while ContinuousClock().now - start < maxWait {
            if case .failure(_) = viewModel.banners {
                break
            }
            await Task.yield()
        }
        
        // Assert: `sections` is failure
        guard case .failure(let error) = viewModel.banners else {
            Issue.record("Expected .failure(_), got \(viewModel.banners)")
            return
        }
        // Assert the error type is the given one
        #expect((error as? TestError) == expectedError)
    }
    
    @Test func `when fetching starts publishes .loading`() async throws {
        // Assert the inputs: BannerFetching(suspend Stub(success)), ImageFetching(dummy) and instantiate the SUT
        let imageFetchingDummy = ImageFetchingDummy()
        let (bannerFetchingStub, controller) = BannerFetchingSuspendStub.makeSuspendable()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingStub,
            imageFetching: imageFetchingDummy
        )
        
        // Act by calling the loadBanners
        viewModel.loadBanners()
        
        // 调度，走到 banners = .loading 后，挂起 task，获取值前切回主线程
        await Task.yield()
        
        // Assert: banners is loading
        guard case .loading = viewModel.banners else {
            Issue.record("Expected .loading, got \(viewModel.banners)")
            return
        }
        
        // 唤醒后台 task，继续执行，避免泄漏
        controller.resume(returning: [])
        
        // 自旋轮询：反复读取viewModel，阻止ARC回收；直到success / 超时
        let maxWait = Duration.milliseconds(500)
        let start = ContinuousClock().now
        while ContinuousClock().now - start < maxWait {
            if case .success(_) = viewModel.banners {
                break
            }
            await Task.yield()
        }
        
        // 挂起等待，阻塞直到完成
        await confirmation { confirmation in
            var cancellable: AnyCancellable?
            cancellable = viewModel.$banners
                .sink { state in
                    if case .success = state {
                        confirmation()
                        cancellable?.cancel()
                    }
                }
            
            // hold cancellable
            _ = cancellable
        }
    }
    
    // MARK: carousel
    @Test func `returns the following banner id in sequence`() async throws {
        // Arrange the inputs: fetching(dummy); instantiate the SUT; set banners to .success
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        let itemA = BannerItem.fixture()
        let itemB = BannerItem.fixture()
        let expectedBannerItems: [BannerItem] = [itemA, itemB]
        viewModel.setBannersForTesting(.success(expectedBannerItems))
        
        // Act by calling the nextBannerId(after:)
        let nextId = viewModel.nextBannerId(after: itemA.id)
        
        // Assert: the id is itemB.id
        #expect(nextId == itemB.id)
    }
    
    @Test func `wraps around to first after last banner`() async throws {
        // Arrange the inputs: fetching(dummy); instantiate the SUT; set banners to .success
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        let itemA = BannerItem.fixture()
        let itemB = BannerItem.fixture()
        let expectedBannerItems: [BannerItem] = [itemA, itemB]
        viewModel.setBannersForTesting(.success(expectedBannerItems))
        
        // Act by calling the nextBannerId(after:)
        let nextId = viewModel.nextBannerId(after: itemB.id)
        
        // Assert: the id is itemA.id
        #expect(nextId == itemA.id)
    }
    
    @Test func `when banners are not in success state returns nil`() async throws {
        // Arrange the inputs: fetching(dummy); instantiate the SUT; set banners to .loading
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        let itemA = BannerItem.fixture()
        viewModel.setBannersForTesting(.loading)
        
        // Act by calling the nextBannerId(after:)
        let nextId = viewModel.nextBannerId(after: itemA.id)
        
        // Assert: the id is nil
        #expect(nextId == nil)
    }
    
    @Test func `when current id cannot be found returns nil`() async throws {
        // Arrange the inputs: fetching(dummy); instantiate the SUT; set banners to .success
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        let itemA = BannerItem.fixture()
        let itemB = BannerItem.fixture()
        let expectedBannerItems: [BannerItem] = [itemA, itemB]
        viewModel.setBannersForTesting(.success(expectedBannerItems))
        
        // Act by calling the nextBannerId(after:)
        let nextId = viewModel.nextBannerId(after: nil)
        
        // Assert: the id is nil
        #expect(nextId == nil)
    }
    
    @Test func `when resolve closure finds destination assigns menu item`() async throws {
        // Arrange: resolve-spy, inputDestination; fetching(dummy); instantiate the SUT;
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        var receivedDestination: BannerDestination? = nil
        let expectedMenuItem = MenuItem.fixture()
        let resolveSpy: (BannerDestination) -> MenuItem? = { destination in
            receivedDestination = destination
            return expectedMenuItem
        }
        
        let inputDestination = BannerDestination.menuItem(id: expectedMenuItem.id)
        
        // Act by calling the setTargetMenuItem
        viewModel.setTargetMenuItem(from: inputDestination, resolve: resolveSpy)
        
        // Assert the given closure is called with the given destination
        let destination = try #require(receivedDestination)
        #expect(destination == inputDestination)
        // Assert the output of the given closure is used
        let targetMenuItem = try #require(viewModel.targetMenuItem)
        #expect(targetMenuItem == expectedMenuItem)
    }
    
    @Test func `when resolve closure cannot find destination assigns nil`() async throws {
        // Arrange: resolve-spy, inputDestination; fetching(dummy); instantiate the SUT;
        let bannerFetchingDummy = BannerFetchingDummy()
        let imageFetchingDummy = ImageFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingDummy
        )
        
        var receivedDestination: BannerDestination? = nil
        let menuItem = MenuItem.fixture()
        let resolveSpy: (BannerDestination) -> MenuItem? = { destination in
            receivedDestination = destination
            return nil
        }
        
        let inputDestination = BannerDestination.menuItem(id: menuItem.id)
        
        // Act by calling the setTargetMenuItem
        viewModel.setTargetMenuItem(from: inputDestination, resolve: resolveSpy)
        
        // Assert the given closure is called with the given destination
        let destination = try #require(receivedDestination)
        #expect(destination == inputDestination)
        // Assert the output of the given closure is used
        #expect(viewModel.targetMenuItem == nil)
    }
    
    @Test func `when fetch image success returns image`() async throws {
        // Assert the inputs: ImageFetching(Stub(success)), BannerFetching(dummy) and instantiate the SUT
        let imageData = UIImage(systemName: "photo")!.jpegData(compressionQuality: 0.8)!
        let imageFetchingStub = ImageFetchingStub(
            returning: .success(imageData)
        )
        let bannerFetchingDummy = BannerFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingStub
        )
        
        // Act by calling the fetchImage + Assert
        let _ = try await viewModel.fetchImage(fromPath: "")
    }
    
    @Test func `when fetch image request fails throws error`() async throws {
        // Assert the inputs: ImageFetching(Stub(failure)), BannerFetching(dummy) and instantiate the SUT
        let expectedError = URLError(.badServerResponse)
        let imageFetchingStub = ImageFetchingStub(
            returning: .failure(expectedError)
        )
        let bannerFetchingDummy = BannerFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingStub
        )
        
        // Act by calling the fetchImage + Assert
        await #expect(throws: URLError.self) {
            try await viewModel.fetchImage(fromPath: "")
        }
    }
    
    @Test func `when image data invalid throws error`() async throws {
        // Assert the inputs: ImageFetching(Stub(success)), BannerFetching(dummy) and instantiate the SUT
        let badData = Data("not an image".utf8)
        let imageFetchingStub = ImageFetchingStub(
            returning: .success(badData)
        )
        let bannerFetchingDummy = BannerFetchingDummy()
        
        let viewModel = BannerCarouselList.ViewModel(
            bannerFetching: bannerFetchingDummy,
            imageFetching: imageFetchingStub
        )
        
        // Act by calling the fetchImage + Assert
        await #expect(throws: ImageError.self) {
            try await viewModel.fetchImage(fromPath: "")
        }
    }
}

