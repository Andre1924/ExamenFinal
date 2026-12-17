import SwiftUI

struct TaskListView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @StateObject private var viewModel: TaskViewModel
    @State private var editing: TaskItem?
    @State private var isCreating = false

    init(userID: String) {
        _viewModel = StateObject(wrappedValue: TaskViewModel(userID: userID))
    }

    var body: some View {
        NavigationStack {
            List {
                if let message = viewModel.errorMessage {
                    Text(message).foregroundStyle(.red)
                }
                ForEach(viewModel.tasks) { task in
                    Button {
                        editing = task
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(task.title).font(.headline)
                            Text(task.description).font(.subheadline)
                            Text(task.createdAt, format: .dateTime.day().month().year())
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                    .swipeActions {
                        Button("Eliminar", role: .destructive) {
                            Task { await viewModel.delete(task) }
                        }
                    }
                }
            }
            .navigationTitle("Mis tareas")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Salir") { auth.signOut() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Nueva", systemImage: "plus") { isCreating = true }
                }
            }
            .sheet(isPresented: $isCreating) {
                TaskFormView(viewModel: viewModel, task: nil)
            }
            .sheet(item: $editing) { task in
                TaskFormView(viewModel: viewModel, task: task)
            }
            .onAppear { viewModel.startListening() }
            .onDisappear { viewModel.stopListening() }
        }
    }
}
