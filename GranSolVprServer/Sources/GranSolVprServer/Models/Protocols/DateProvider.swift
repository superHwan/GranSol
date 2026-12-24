import Foundation

struct DateProvider: DateProviding {
    func now() -> Date {
        Date.now
    }
}
