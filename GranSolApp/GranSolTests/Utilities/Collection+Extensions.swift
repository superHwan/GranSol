//
//  Collection+Extensions.swift

extension Collection {
    /// Returns the element in the specified index if it is within range, otherwise nil.
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
