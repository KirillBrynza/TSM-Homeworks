import SwiftUI
import FirebaseFirestore

struct FavoritesView: View {
    @StateObject private var favorites = FavoritesManager.shared

    @State private var ads: [Ad] = []
    @State private var isLoading = false

    private let database = Firestore.firestore()

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var favoriteAds: [Ad] {
        ads.filter {
            favorites.favoriteIDs.contains($0.id)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(AppColors.primary)
                } else if favoriteAds.isEmpty {
                    ContentUnavailableView(
                        "Избранное пусто",
                        systemImage: "heart",
                        description: Text(
                            "Сохраняйте понравившиеся автомобили"
                        )
                    )
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: columns,
                            spacing: 14
                        ) {
                            ForEach(favoriteAds) { ad in
                                AdCardView(ad: ad)
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        await loadFavorites()
                    }
                }
            }
            .navigationTitle("Избранное")
            .task {
                await loadFavorites()
            }
            .onChange(of: favorites.favoriteIDs) {
                Task {
                    await loadFavorites()
                }
            }
        }
    }

    @MainActor
    private func loadFavorites() async {
        guard !isLoading else { return }

        isLoading = true
        defer { isLoading = false }
        
        await favorites.syncWithFirestore()

        guard !favorites.favoriteIDs.isEmpty else {
            ads = []
            return
        }

        do {
            let snapshot = try await database
                .collection("ads")
                .getDocuments()

            ads = snapshot.documents.compactMap { document in
                let data = document.data()

                guard
                    favorites.favoriteIDs.contains(document.documentID),
                    let title = data["title"] as? String,
                    let description = data["description"] as? String,
                    let category = data["category"] as? String,
                    let city = data["city"] as? String,
                    let userId = data["userId"] as? String,
                    let price = (data["price"] as? NSNumber)?.doubleValue,
                    let timestamp = data["createdAt"] as? Timestamp
                else {
                    return nil
                }

                return Ad(
                    id: document.documentID,
                    title: title,
                    description: description,
                    price: price,
                    category: category,
                    city: city,
                    userId: userId,
                    createdAt: timestamp.dateValue(),
                    imageURLs: data["imageURLs"] as? [String] ?? []
                )
            }
        } catch {
            print("Ошибка загрузки объявлений избранного: \(error)")
        }
    }
}

#Preview {
    FavoritesView()
}
