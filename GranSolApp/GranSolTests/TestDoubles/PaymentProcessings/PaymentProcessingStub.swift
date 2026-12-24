//
//  PaymentProcessingStub.swift

@testable import GranSol

class PaymentProcessingStub: PaymentProcessing {
    private(set) var result: Result<Void, Error>
    
    init(result: Result<Void, Error>) {
        self.result = result
    }
    
    func process(order: Order) async throws {
        // Sleep to emulate the async behavior
//        try await Task.sleep(for: .milliseconds(500))
        
        switch result {
        case .success(_):
            return ()
        case .failure(let error):
            throw error
        }
    }
}
