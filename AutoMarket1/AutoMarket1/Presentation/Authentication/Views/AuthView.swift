import SwiftUI

struct AuthView: View {
    
    @StateObject private var viewModel = AuthViewModel()
    
    @State private var showRegister = false
    
    var body: some View {
        Group {
            if let user = viewModel.currentUser {
                MainTabView(
                    user: user,
                    onSignOut: {
                        viewModel.signOut()
                    }
                )
            } else if showRegister {
                RegisterView(viewModel: viewModel) {
                    showRegister = false
                }
            } else {
                LoginView(viewModel: viewModel) {
                    showRegister = true
                }
            }
        }
        .animation(.easeInOut, value: showRegister)
    }
}
