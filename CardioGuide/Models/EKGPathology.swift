import Foundation

struct EKGPathology: Identifiable {
    var id: Int
    var name: String
    var description: String
    var categoryId: Int
    var imageNames: [String]
}
