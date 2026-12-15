import Foundation
import SwiftData

@Model
final class ChatMessage {
    enum Role: String, Codable { case user, coach }

    var role: Role
    var text: String
    var imageFilename: String?
    /// JSON of the AI's proposed actions (log meal, add water, ...), shown as confirm cards.
    var proposedActionsJSON: String?
    var createdAt: Date

    init(role: Role, text: String, imageFilename: String? = nil, proposedActionsJSON: String? = nil) {
        self.role = role
        self.text = text
        self.imageFilename = imageFilename
        self.proposedActionsJSON = proposedActionsJSON
        self.createdAt = .now
    }
}
