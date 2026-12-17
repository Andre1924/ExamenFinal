import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct TaskControlApp: App {
    @StateObject private var auth: AuthViewModel

    init() {
        FirebaseApp.configure()
        _auth = StateObject(wrappedValue: AuthViewModel())
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let uid = auth.userID {
                    TaskListView(userID: uid).id(uid)
                } else {
                    LoginView()
                }
            }
            .environmentObject(auth)
            .onOpenURL { GIDSignIn.sharedInstance.handle($0) }
        }
    }
}
