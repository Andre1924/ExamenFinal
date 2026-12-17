import Foundation
import FirebaseFirestore

@MainActor
final class TaskViewModel: ObservableObject {
    @Published var tasks: [TaskItem] = []
    @Published var errorMessage: String?

    private let collection: CollectionReference
    private var listener: ListenerRegistration?

    init(userID: String) {
        collection = Firestore.firestore().collection("users").document(userID).collection("tasks")
    }

    func startListening() {
        guard listener == nil else { return }
        listener = collection.order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                Task { @MainActor in
                    if let error {
                        self?.errorMessage = error.localizedDescription
                        return
                    }
                    self?.tasks = snapshot?.documents.compactMap { try? $0.data(as: TaskItem.self) } ?? []
                }
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    func save(id: String?, title: String, description: String) async {
        do {
            if let id {
                try await collection.document(id).updateData(["title": title, "description": description])
            } else {
                try await collection.document().setData([
                    "title": title,
                    "description": description,
                    "createdAt": Timestamp(date: Date())
                ])
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ task: TaskItem) async {
        guard let id = task.id else { return }
        do {
            try await collection.document(id).delete()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
