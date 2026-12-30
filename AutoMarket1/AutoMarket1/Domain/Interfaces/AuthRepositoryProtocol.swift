import Foundation

protocol AuthRepositoryProtocol {
    func signIn(email: String, password: String) async throws -> AppUser

    func signUp(
        email: String,
        password: String,
        name: String
    ) async throws -> AppUser

    func signOut() throws

    func getCurrentUser() -> AppUser?
}
