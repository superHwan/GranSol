@testable import GranSolVprServer
import Testing
import Foundation
import os


final class DateProvidingStub: DateProviding, @unchecked Sendable {
    private let lock: OSAllocatedUnfairLock<Date>
    
    init(startDate: Date) {
        lock = OSAllocatedUnfairLock(initialState: startDate)
    }
    
    func now() -> Date {
        lock.withLock { $0 }
    }
    
    func advance(by seconds: TimeInterval) {
        lock.withLock {
            $0 = $0.addingTimeInterval(seconds)
        }
    }
}

