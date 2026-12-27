import ActivityKit
import Foundation

struct DoughAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var stage: String
        var start: Date
        var end: Date?
        var made: Int?
    }
    var batchID: UUID
    var name: String
    var balls: Int
    var weight: Double
}
