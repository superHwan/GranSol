//
//  MenuFetchingSuspendStub.swift
// 供中间状态 .loading 测试用
// 持有续体，挂起期间测试 .loading，挂起返回 .success/.failure

@testable import GranSol

class MenuFetchingSuspendStub: MenuFetching {
    private var continuation: CheckedContinuation<[MenuItem], Error>? // 调用 resume 之前，保存续体
    
    private init() {}
    
    static func makeSuspenable() -> (stub: MenuFetchingSuspendStub, controller: SuspensionController) {
        let stub = MenuFetchingSuspendStub()
        return (stub, SuspensionController(stub: stub))
    }
    
    func fetchMenu() async throws -> [MenuItem] {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
        }
    }
    
    struct SuspensionController {
        private weak var stub: MenuFetchingSuspendStub?
        
        fileprivate init(stub: MenuFetchingSuspendStub) {
            self.stub = stub
        }
        
        func resume(returning items: [MenuItem]) {
            // 1. 捕获续体到局部常量
            guard let stub,
                  let continuation = stub.continuation else { return }
            // 2. 将成员continuation置nil，避免竞态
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
