import Distributed
import Transmission
import Foundation

public struct ChatMessage: Codable, Sendable, Equatable {
    public let id: UUID
    public let sender: String
    public let content: String
    public let timestamp: Date

    public init(sender: String, content: String) {
        self.id = UUID()
        self.sender = sender
        self.content = content
        self.timestamp = Date()
    }
}

public struct ChatUser: Codable, Sendable, Hashable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public distributed actor ChatRoom {
    public typealias ActorSystem = TransmissionSystem

    private var messages: [ChatMessage] = []
    private var users: Set<ChatUser> = []

    public init(actorSystem: ActorSystem) {
        self.actorSystem = actorSystem
    }

    public distributed func join(user: ChatUser) async -> [ChatMessage] {
        users.insert(user)
        let systemMessage = ChatMessage(sender: "System", content: "\(user.name) joined the chat")
        messages.append(systemMessage)
        return Array(messages.suffix(50))
    }

    public distributed func leave(user: ChatUser) async {
        users.remove(user)
        let systemMessage = ChatMessage(sender: "System", content: "\(user.name) left the chat")
        messages.append(systemMessage)
    }

    public distributed func send(message: ChatMessage) async {
        messages.append(message)
        if messages.count > 1000 {
            messages.removeFirst(messages.count - 1000)
        }
    }

    public distributed func getUsers() async -> [ChatUser] {
        return Array(users)
    }

    public distributed func getRecentMessages(count: Int) async -> [ChatMessage] {
        return Array(messages.suffix(count))
    }
}
