import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var auth: AuthViewModel
    @State private var email = ""
    @State private var password = ""

    private var isInvalid: Bool {
        email.isEmpty || password.count < 6 || auth.isLoading
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Correo electrónico", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Contraseña (mínimo 6)", text: $password)
                }
                Section {
                    Button("Iniciar sesión") {
                        Task { await auth.signIn(email: email, password: password) }
                    }
                    .disabled(isInvalid)
                    Button("Crear cuenta") {
                        Task { await auth.register(email: email, password: password) }
                    }
                    .disabled(isInvalid)
                    Button("Continuar con Google") {
                        Task { await auth.signInWithGoogle() }
                    }
                    .disabled(auth.isLoading)
                }
                if let message = auth.errorMessage {
                    Text(message).foregroundStyle(.red)
                }
            }
            .navigationTitle("TaskControl")
        }
    }
}
