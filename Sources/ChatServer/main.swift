import Vapor
import Transmission
import TransmissionVapor
import ChatTypes
import Distributed

@main
struct ChatServerApp {
    static func main() async throws {
        var env = try Environment.detect()
        try LoggingSystem.bootstrap(from: &env)

        let app = try await Application.make(env)

        let system = TransmissionSystem.server(id: "chat-server")

        let roomID = ActorIdentity(id: "chat-room", node: system.nodeID)
        _ = system.makeLocalActor(id: roomID) {
            ChatRoom(actorSystem: system)
        }

        try app.transmission.register(system)
        try app.transmission.configure(path: "transmission")

        app.get("health") { _ in "OK" }

        print("Chat server starting on ws://0.0.0.0:8080/transmission")
        print("Chat room registered as 'chat-room' on node '\(system.nodeID.id)'")

        try await app.execute()
    }
}
