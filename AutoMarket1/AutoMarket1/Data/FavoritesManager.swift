import Foundation
import Combine

@MainActor
final class FavoritesManager: ObservableObject {
    static let shared = FavoritesManager()

    @Published private(set) var favoriteIDs: Set<String> = []

    private let storageKey = "favoriteAdIDs"
    private let repository = FavoritesRepository()

    private init() {
        let savedIDs = UserDefaults.standard.stringArray(
            forKey: storageKey
        ) ?? []

        favoriteIDs = Set(savedIDs)
    }

    func isFavorite(_ adID: String) -> Bool {
        favoriteIDs.contains(adID)
    }

    func toggleFavorite(_ adID: String) {
        let shouldAdd = !favoriteIDs.contains(adID)

        if shouldAdd {
            favoriteIDs.insert(adID)
        } else {
            favoriteIDs.remove(adID)
        }

        saveLocally()

        Task {
            do {
                try await repository.setFavorite(
                    shouldAdd,
                    adID: adID
                )
            } catch {
                print("Ошибка синхронизации избранного: \(error)")
            }
        }
    }

    func syncWithFirestore() async {
        do {
            let remoteIDs = try await repository.fetchFavoriteIDs()

            favoriteIDs = remoteIDs
            saveLocally()
        } catch {
            print("Ошибка загрузки избранного: \(error)")
            // При ошибке сохраняем локальные данные.
        }
    }

    private func saveLocally() {
        UserDefaults.standard.set(
            Array(favoriteIDs),
            forKey: storageKey
        )
    }
}
