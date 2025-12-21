import Transmission
import ChatTypes
import Distributed
import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

@main
struct ChatClientApp {
    static func main() async throws {
        setbuf(stdout, nil)

        let serverURL = ProcessInfo.processInfo.environment["CHAT_SERVER"] ?? "ws://localhost:8080/transmission"
        let userName = ProcessInfo.processInfo.environment["CHAT_USER"] ?? "User-\(UUID().uuidString.prefix(4))"

        print("Connecting to \(serverURL) as \(userName)...")

        let system = TransmissionSystem(id: "client-\(userName)")
        try await system.connect(to: serverURL)

        print("Connected! Resolving chat room...")

        let roomID = ActorIdentity(id: "chat-room", node: NodeIdentity(id: "chat-server"))
        let chatRoom = try ChatRoom.resolve(id: roomID, using: system)

        let user = ChatUser(id: UUID().uuidString, name: userName)
        let recentMessages = try await chatRoom.join(user: user)

        print("Joined chat room!")
        if !recentMessages.isEmpty {
            print("Recent messages:")
            for msg in recentMessages {
                print("  [\(msg.sender)]: \(msg.content)")
            }
        }

        print("\nType messages to send (Ctrl+C to exit):")

        while let line = readLine() {
            guard !line.isEmpty else { continue }

            if line == "/users" {
                let users = try await chatRoom.getUsers()
                print("Online users: \(users.map { $0.name }.joined(separator: ", "))")
                continue
            }

            if line == "/quit" {
                break
            }

            let message = ChatMessage(sender: userName, content: line)
            try await chatRoom.send(message: message)
        }

        try await chatRoom.leave(user: user)
        print("Goodbye!")
    }
}
