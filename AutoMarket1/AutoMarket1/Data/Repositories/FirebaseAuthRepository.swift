import Foundation
import FirebaseAuth

final class FirebaseAuthRepository: AuthRepositoryProtocol {

    private let auth: Auth

    init(auth: Auth = FirebaseAuth.Auth.auth()) {
        self.auth = auth
    }

    func signIn(
        email: String,
        password: String
    ) async throws -> AppUser {

        let result = try await auth.signIn(
            withEmail: email,
            password: password
        )

        return AppUser(
            id: result.user.uid,
            email: result.user.email ?? email,
            name: result.user.displayName ?? ""
        )
    }

    func signUp(
        email: String,
        password: String,
        name: String
    ) async throws -> AppUser {

        let result = try await auth.createUser(
            withEmail: email,
            password: password
        )

        let changeRequest = result.user.createProfileChangeRequest()
        changeRequest.displayName = name

        try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<Void, Error>) in

            changeRequest.commitChanges { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }

        return AppUser(
            id: result.user.uid,
            email: result.user.email ?? email,
            name: name
        )
    }

    func signOut() throws {
        try auth.signOut()
    }

    func getCurrentUser() -> AppUser? {
        guard let user = auth.currentUser else {
            return nil
        }

        return AppUser(
            id: user.uid,
            email: user.email ?? "",
            name: user.displayName ?? ""
        )
    }
}
