import Vapor

struct ImageFile: Content {
    let id: UUID
    let name: String
    let url: String
    
    init(nr: Int, name: String) {
        self.id = UUID()
        self.name = name.applyingTransform(.toUnicodeName, reverse: false)!
            .replacingOccurrences(of: "\\N", with: "")
            .components(separatedBy: CharacterSet.punctuationCharacters)
            .joined()
            .components(separatedBy: .whitespaces)
            .map { $0.capitalized }
            .joined(separator: " ")
        
        self.url = "/image?\(nr)"
    }
}
