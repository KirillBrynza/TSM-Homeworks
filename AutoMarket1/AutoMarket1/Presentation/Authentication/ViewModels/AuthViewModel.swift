import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {

    @Published var currentUser: AppUser?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let repository: AuthRepositoryProtocol

    init(repository: AuthRepositoryProtocol = FirebaseAuthRepository()) {
        self.repository = repository
        self.currentUser = repository.getCurrentUser()
    }


    func signIn(email: String, password: String) async {

        guard validateEmail(email) else {
            errorMessage = "Введите корректный email"
            return
        }

        guard !password.isEmpty else {
            errorMessage = "Введите пароль"
            return
        }

        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        do {
            currentUser = try await repository.signIn(
                email: email.trimmingCharacters(in: .whitespaces),
                password: password
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(
        email: String,
        password: String,
        name: String
    ) async {

        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)

        guard !trimmedName.isEmpty else {
            errorMessage = "Введите ваше имя"
            return
        }

        guard validateEmail(trimmedEmail) else {
            errorMessage = "Введите корректный email"
            return
        }

        guard password.count >= 6 else {
            errorMessage = "Пароль должен содержать минимум 6 символов"
            return
        }

        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        do {
            currentUser = try await repository.signUp(
                email: trimmedEmail,
                password: password,
                name: trimmedName
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        do {
            try repository.signOut()
            currentUser = nil
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func validateEmail(_ email: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#

        return email.range(
            of: pattern,
            options: .regularExpression
        ) != nil
    }
}
