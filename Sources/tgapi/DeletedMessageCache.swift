import Foundation

final class SaveDeletedMessages {
    static let key = "TGExtraSaveDeletedMessages"
    static var isEnabled: Bool {
        return UserDefaults.standard.bool(forKey: key)
    }
}

final class DeletedMessageCache {
    static let shared = DeletedMessageCache()

    private let queue = DispatchQueue(label: "tgextra.deletedMessageCache")
    private var messagesById: [Int32: Api.Message] = [:]
    private var deletedIds: Set<Int32> = []

    func store(message: Api.Message) {
        guard SaveDeletedMessages.isEnabled else { return }
        switch message {
        case let .message(_, _, id, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _):
            queue.async { self.messagesById[id] = message }
        case let .messageService(_, id, _, _, _, _, _, _, _):
            queue.async { self.messagesById[id] = message }
        case let .messageEmpty(_, id, _):
            queue.async { self.messagesById[id] = message }
        }
    }

    func markDeleted(ids: [Int32]) {
        guard SaveDeletedMessages.isEnabled else { return }
        queue.async {
            for id in ids {
                self.deletedIds.insert(id)
            }
        }
    }

    func fetch(id: Int32) -> Api.Message? {
        return queue.sync { messagesById[id] }
    }

    func isDeleted(id: Int32) -> Bool {
        return queue.sync { deletedIds.contains(id) }
    }
}