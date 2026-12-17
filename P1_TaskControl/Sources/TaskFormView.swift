import SwiftUI

struct TaskFormView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: TaskViewModel
    let task: TaskItem?
    @State private var title: String
    @State private var description: String

    init(viewModel: TaskViewModel, task: TaskItem?) {
        self.viewModel = viewModel
        self.task = task
        _title = State(initialValue: task?.title ?? "")
        _description = State(initialValue: task?.description ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Título", text: $title)
                TextField("Descripción", text: $description, axis: .vertical)
            }
            .navigationTitle(task == nil ? "Nueva tarea" : "Editar tarea")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        Task { await viewModel.save(id: task?.id, title: title, description: description) }
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
