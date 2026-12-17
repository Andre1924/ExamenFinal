import Foundation
import FirebaseFirestore

struct TaskItem: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var createdAt: Date
}
