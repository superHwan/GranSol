//
//  BannerFetchingSuspendStub.swift
// 供中间状态 .loading 测试用
// 持有续体，挂起期间测试 .loading，挂起返回 .success/.failure

@testable import GranSol

class BannerFetchingSuspendStub: BannerFetching {
    private var continuation: CheckedContinuation<[BannerItem], Error>? // 调用 resume 前，保存续体
    
    private init() {}
    
    static func makeSuspendable() -> (stub: BannerFetchingSuspendStub, controller: SuspensionController) {
        let stub = BannerFetchingSuspendStub()
        return (stub, SuspensionController(stub: stub))
    }
    
    func fetchBanners() async throws -> [BannerItem] {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
        }
    }
    
    struct SuspensionController {
        private weak var stub: BannerFetchingSuspendStub?
        
        fileprivate init(stub: BannerFetchingSuspendStub) {
            self.stub = stub
        }
        
        func resume(returning items: [BannerItem]) {
            // 1. 捕获续体到局部变量
            guard let stub,
                  let continuation = stub.continuation else { return }
            // 2. 将成员 continuation 置 nil，避免竞态
            stub.continuation = nil
            // 3. 局部常量执行
            continuation.resume(returning: items)
        }
        
        func resume(throwing error: Error) {
            guard let stub,
                  let continuation = stub.continuation else { return }
            stub.continuation = nil
            
            continuation.resume(throwing: error)
        }
    }
}
