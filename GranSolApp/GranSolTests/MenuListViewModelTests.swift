//
//  MenuListViewModelTests.swift

@testable import GranSol
import Testing
import RemoteData
import Combine

@MainActor
class MenuListViewModelTests {
    var cancellables = Set<AnyCancellable>()
    let dummyClosure: ([MenuItem]) -> [MenuSection] = { item in
        return []
    }
    
    // 原本由调用方使用 menuGrouping 处理后传值，改为内部自行使用menuGrouping获得值
    @Test(.disabled()) func `uses the given grouping menu function`() throws {
        // Arrange the inputs: fetching(Stub(success)), the grouping closure( ([MenuItem]) -> [MenuSection], spy)
        var receivedMenu: [MenuItem]? = nil
        let expectedMenuSections = [MenuSection.fixture()]
        let spyClosure: ([MenuItem]) -> [MenuSection] = { menu in
            receivedMenu = menu
            return expectedMenuSections
        }
        
        let inputMenu = [MenuItem.fixture()]
        let menuFetching = MenuFetchingStub(
            returning: .success(inputMenu)
        )
        
        // Act on the SUT
        let viewModel = MenuList.ViewModel(
            menuFetching: menuFetching,
            menuGrouping: spyClosure
        )
        
        // Assert the given closure is called with the given menu
        let menu = try #require(receivedMenu)
        #expect(menu == inputMenu)
        // Assert the output of the given closure is used
        guard case .success(let sections) = viewModel.sections else {
            Issue.record("Expected .success, got \(viewModel.sections)")
            return
        }
        #expect(sections == expectedMenuSections)
//        #expect(viewModel.sections == expectedMenuSections) // sections: [MenuSections] 的写法
    }
    
    // MARK: State (notAsked, loading, success, failure)
    @Test func `before fetching starts publishes .notAsked`() async throws {
        // Arrange the inputs: fetching(dummy), grouping(dummy)
        let menuFetchingDummy = MenuFetchingDummy()
        
        // Act: instantiate the SUT
        let viewModel = MenuList.ViewModel(
            menuFetching: menuFetchingDummy,
            menuGrouping: dummyClosure
        )
        // Assert the sections is .notAsked
        guard case .notAsked = viewModel.sections else {
            Issue.record("Expected .notAsked, got \(viewModel.sections)")
            return
        }
    }
    
    @Test func `when fetching succeeds publishes .success`() async throws {
        // Assert the inputs: fetching(Stub(success)), grouping(spy) and instantiate the SUT
        let inputMenu = [MenuItem.fixture()]
        let menuFetchingStub = MenuFetchingStub(
            returning: .success(inputMenu)
        )
        
        var receivedMenu: [MenuItem]? = nil
        let expectedMenuSections = [MenuSection.fixture()]
        let spyClosure: ([MenuItem]) -> [MenuSection] = { menu in
            receivedMenu = menu
            return expectedMenuSections
        }
        
        let viewModel = MenuList.ViewModel(
            menuFetching: menuFetchingStub,
            menuGrouping: spyClosure
        )
        
        // Act by calling the loadMenu
        viewModel.loadMenu()
        
        // 自旋轮询：反复读取viewModel，阻止ARC回收；直到success / 超时
        let maxWait = Duration.milliseconds(500)
        let start = ContinuousClock().now
        while ContinuousClock().now - start < maxWait {
            if case .success(_) = viewModel.sections {
                break
            }
            await Task.yield()
        }
        
        // Assert the given closure is called with the given menu
        let menu = try #require(receivedMenu)
        #expect(menu == inputMenu)
        
        // Assert: `sections` is success
        guard case .success(let sections) = viewModel.sections else {
            Issue.record("Expected .success(_), got \(viewModel.sections)")
            return
        }
        // Assert the output of the given closure is used
        #expect(sections == expectedMenuSections)
    }
    
    @Test func `when fetching fails publishes .fail`() async throws {
        // Assert the inputs: fetching(Stub(failure)), grouping(spy) and instantiate the SUT
        let inputError = TestError(id: 1)
        let menuFetchingStub = MenuFetchingStub(
            returning: .failure(inputError)
        )
        
        let viewModel = MenuList.ViewModel(
            menuFetching: menuFetchingStub,
            menuGrouping: dummyClosure
        )
        
        // Act by calling the loadMenu
        viewModel.loadMenu()
        
        // 自旋轮询：反复读取viewModel，阻止ARC回收；直到failure / 超时
        let maxWait = Duration.milliseconds(500)
        let start = ContinuousClock().now
        while ContinuousClock().now - start < maxWait {
            if case .failure(_) = viewModel.sections {
                break
            }
            await Task.yield()
        }
        
        // Assert: `sections` is failure
        guard case .failure(let error) = viewModel.sections else {
            Issue.record("Expected .failure(_), got \(viewModel.sections)")
            return
        }
        // Assert the error type is the given one
        #expect((error as? TestError) == inputError)
    }
    
    // 卡着异步操作，检查瞬时状态 loading，使用 sink 可能有竞态风险
    @Test func `when fetching starts publishes .loading`() async throws {
        // Assert the inputs: fetching(suspend stub), grouping(dummy) and instantiate the SUT
        let (stub, controller) = MenuFetchingSuspendStub.makeSuspenable()
        
        let viewModel = MenuList.ViewModel(
            menuFetching: stub,
            menuGrouping: dummyClosure
        )
        
        // Act by calling the loadMenu
        viewModel.loadMenu()
        
        
        // 调度，走到 sections = .loading 后，挂起 task，获取值前切回主线程
        await Task.yield()
        
        // Assert: `sections` is loading
        guard case .loading = viewModel.sections else {
            Issue.record("Expected .loading, got \(viewModel.sections)")
            return
        }
        
        // 唤醒后台 task，继续执行，避免泄漏
        controller.resume(returning: [])
        
        // 自旋轮询：反复读取viewModel，阻止ARC回收；直到success / 超时
        let maxWait = Duration.milliseconds(500)
        let start = ContinuousClock().now
        while ContinuousClock().now - start < maxWait {
            if case .success(_) = viewModel.sections {
                break
            }
            await Task.yield()
        }
//        await viewModel.fetchTask?.value // fetchTask 为 fileprivate 可用
        
        // 挂起等待，阻塞直到完成
        await confirmation { confirmation in
            var cancellable: AnyCancellable?
            cancellable = viewModel.$sections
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
    
    // MARK: emits multiple values
    @Test func `when fetcing success emits notAsked, loading, success`() async throws {
        // Arrange the inputs: fetching(stub), grouping(spy); the recorder: receivedValues; instantiate the SUT
        var receivedMenu: [MenuItem]? = nil
        let expectedMenuSections = [MenuSection.fixture()]
        let spyClosure: ([MenuItem]) -> [MenuSection] = { menu in
            receivedMenu = menu
            return expectedMenuSections
        }
        
        let inputMenu = [MenuItem.fixture()]
        let menuFetchingStub = MenuFetchingStub(
            returning: .success(inputMenu)
        )
        
        let viewModel = MenuList.ViewModel(
            menuFetching: menuFetchingStub,
            menuGrouping: spyClosure
        )
        
        var receivedValues: [RemoteData<[MenuSection], Error>] = []
        
        // Arrange: subscribe to SUT's sections
        await confirmation("Received full sequence: notAsked -> loading -> success") { confirmation in
            viewModel.$sections
                .sink { value in
                    // Store the new value the Publisher emitted
                    receivedValues.append(value)
                    
                    // Inspect the `receivedValues` to decide whether to
                    // continue collecting values : expect to receive three values
                    if receivedValues.count == 3 {
                        confirmation() // end the event
                    }
                }
                .store(in: &cancellables)
            
            // Act by calling the loadMenu
            viewModel.loadMenu()
            
            // 自旋轮询：反复读取viewModel，阻止ARC回收；直到success / 超时
            let maxWait = Duration.milliseconds(500)
            let start = ContinuousClock().now
            while ContinuousClock().now - start < maxWait {
                if case .success(_) = viewModel.sections {
                    break
                }
                await Task.yield()
            }
        }
        
        // Assert
        // Three event was received
        #expect(receivedValues.count == 3)
        
        // the first is .notAsked
        guard case .notAsked = receivedValues.first else {
            Issue.record("Expected .notAsked, got \(receivedValues.first)")
            return
        }
        
        // the second is .loading
        guard case .loading = receivedValues[safe: 1] else {
            Issue.record("Expected .loading, got \(receivedValues[safe: 1])")
            return
        }
        
        // the third is the result of the received sections and the given grouping closure
        // Assert the given closure is called with the given menu
        #expect(receivedMenu == inputMenu) // 是否保留
        guard case .success(let s) = receivedValues[safe: 2] else {
            Issue.record("Expected to receive a successful value, got \(viewModel.sections)")
            return
        }
        // Assert the output of the given closure is used
        #expect(s == expectedMenuSections)
    }
    
    // MARK: selectedBySideBar
    @Test func `when selectedBySidebar called, set selectedMenuSection and source to sidebarTap, enable isForcedScrolling`() {
        // Arrange the inputs: fetching(dummy), grouping(dummy) and instantiate the SUT
        let expectedMenuSection = MenuSection.fixture()
        
        let viewModel = MenuList.ViewModel(
            menuFetching: MenuFetchingDummy(),
            menuGrouping: dummyClosure
        )
        
        // Act by calling selectedBySideBar(_:)
        viewModel.selectedBySidebar(expectedMenuSection)
        
        // Assert the selectedMenuSection is the given one
        #expect(viewModel.selectedMenuSection == expectedMenuSection)
        // Assert the source is sidebar
        #expect(viewModel.selectionSource == .sidebarTap)
        // Assert it turns isForcedScrolling to true
        #expect(viewModel.isForcedScrolling)
    }
    
    // MARK: selectedByAutoTrack
    @Test func `when selectedByAutoTrack called and source is sidebarTap, do nothing`() {
        // Arrange the inputs: fetching(dummy), grouping(dummy) and instantiate the SUT
        let expectedMenuSection = MenuSection.fixture(category: .dessert)
        let autoTrackMenuSection = MenuSection.fixture(category: .drink)
        
        let viewModel = MenuList.ViewModel(
            menuFetching: MenuFetchingDummy(),
            menuGrouping: dummyClosure
        )
        
        // calling selectedBySidebar to set source
        viewModel.selectedBySidebar(expectedMenuSection)
        #expect(viewModel.selectionSource == .sidebarTap)
        
        // Act by calling selectedByAutoTrack(_:)
        viewModel.selectedByAutoTrack(autoTrackMenuSection)
        
        // Assert the selectedMenuSection is the given one
        #expect(viewModel.selectedMenuSection == expectedMenuSection)
    }
    
    @Test func `when selectedByAutoTrack called and source not sidebarTap and section different, update selectedMenuSection and source to autoTrack`() {
        // Arrange the inputs: fetching(dummy), grouping(dummy) and instantiate the SUT
        let beMenuSection = MenuSection.fixture(category: .starter)
        let expectedMenuSection = MenuSection.fixture(category: .drink)
        
        let viewModel = MenuList.ViewModel(
            menuFetching: MenuFetchingDummy(),
            menuGrouping: dummyClosure
        )
        
        // calling selectedBySidebar(_:) to set section
        viewModel.selectedBySidebar(beMenuSection)
        #expect(viewModel.selectedMenuSection == beMenuSection)
        #expect(viewModel.selectionSource == .sidebarTap)
        
        // simulate the idle phase
        viewModel.finishForcedScroll()
        
        // Act by calling selectedByAutoTrack(_:)
        viewModel.selectedByAutoTrack(expectedMenuSection)
        
        // Assert the selectedMenuSection is the given one
        #expect(viewModel.selectedMenuSection == expectedMenuSection)
        // Assert the source is autoTrack
        #expect(viewModel.selectionSource == .autoTrack)
    }
    
    // 模拟在[0, 40] 区间内滑动，由于0/40处已设为selectedMenuSection，避免区间内重复设置
    @Test func `when selectedByAutoTrack called and section same as current selectedMenuSection, do nothing`() {
        // Arrange the inputs: fetching(dummy), grouping(dummy) and instantiate the SUT
        let expectedMenuSection = MenuSection.fixture()
        
        let viewModel = MenuList.ViewModel(
            menuFetching: MenuFetchingDummy(),
            menuGrouping: dummyClosure
        )
        
        // calling selectedByAutoTrack(_:) to set section
        viewModel.selectedByAutoTrack(expectedMenuSection)
        #expect(viewModel.selectedMenuSection == expectedMenuSection)
        
        // Act by calling selectedByAutoTrack(_:) with the same section
        viewModel.selectedByAutoTrack(expectedMenuSection)
        // Assert the selectedMenuSection is the given one
        #expect(viewModel.selectedMenuSection == expectedMenuSection)
        // Assert the source is autoTrack
        #expect(viewModel.selectionSource == .autoTrack)
        // Assert isForcedScrolling is false
        #expect(viewModel.isForcedScrolling == false)
    }
    
    // MARK: selectInitialSection
    @Test func `when initial selects the specified menu section`() {
        // Arrange the inputs: fetching(dummy), grouping(dummy) and instantiate the SUT + MenuSection
        let expectedMenuSection = MenuSection.fixture()
        
        let viewModel = MenuList.ViewModel(
            menuFetching: MenuFetchingDummy(),
            menuGrouping: dummyClosure
        )
        
        // Assert: before initial, selectedMenuSection is nil
        #expect(viewModel.selectedMenuSection == nil)
        
        // Act by calling selectInitialSection()
        viewModel.selectInitialSection(expectedMenuSection)
        
        // Assert the selectedMenuSection is the given one
        #expect(viewModel.selectedMenuSection == expectedMenuSection)
    }
}
