import Foundation
import FirebaseAuth
import FirebaseFirestore

final class FavoritesRepository {
    private let database = Firestore.firestore()

    private func favoritesCollection(for userId: String) -> CollectionReference {
        database
            .collection("users")
            .document(userId)
            .collection("favorites")
    }

    func fetchFavoriteIDs() async throws -> Set<String> {
        guard let userId = Auth.auth().currentUser?.uid else {
            return []
        }

        let snapshot = try await favoritesCollection(for: userId)
            .getDocuments()

        return Set(snapshot.documents.map { $0.documentID })
    }

    func setFavorite(_ isFavorite: Bool, adID: String) async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            return
        }

        let document = favoritesCollection(for: userId)
            .document(adID)

        if isFavorite {
            try await document.setData([
                "adId": adID,
                "createdAt": FieldValue.serverTimestamp()
            ])
        } else {
            try await document.delete()
        }
    }
}
