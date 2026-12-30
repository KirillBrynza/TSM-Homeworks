
import SwiftUI
import FirebaseFirestore

struct ProfileView: View {

    let user: AppUser
    let onSignOut: () -> Void

    @State private var myAds: [Ad] = []
    @State private var isLoading = false
    @State private var selectedAd: Ad?
    @State private var showDeleteConfirmation = false
    @State private var deletingAdID: String?
    @State private var errorMessage: String?

    private let database = Firestore.firestore()

    var body: some View {
        NavigationStack {
            List {
                Section("Информация") {
                    LabeledContent("Имя", value: user.name)
                    LabeledContent("Email", value: user.email)
                }

                Section("Мои объявления") {
                    if isLoading {
                        ProgressView()
                    } else if myAds.isEmpty {
                        Text("У вас пока нет объявлений")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(myAds) { ad in
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(ad.title)
                                        .font(.headline)

                                    Text(ad.formattedPrice)
                                        .foregroundStyle(AppColors.primary)

                                    Text(ad.city)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Button(role: .destructive) {
                                    selectedAd = ad
                                    showDeleteConfirmation = true
                                } label: {
                                    if deletingAdID == ad.id {
                                        ProgressView()
                                    } else {
                                        Image(systemName: "trash")
                                            .foregroundStyle(.red)
                                    }
                                }
                                .disabled(deletingAdID != nil)
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        onSignOut()
                    } label: {
                        Label(
                            "Выйти из аккаунта",
                            systemImage: "rectangle.portrait.and.arrow.right"
                        )
                    }
                }
            }
            .navigationTitle("Профиль")
            .task {
                await loadMyAds()
            }
            .alert(
                "Удалить объявление?",
                isPresented: $showDeleteConfirmation
            ) {
                Button("Отмена", role: .cancel) {
                    selectedAd = nil
                }

                Button("Удалить", role: .destructive) {
                    Task {
                        await deleteSelectedAd()
                    }
                }
            } message: {
                Text("Объявление «\(selectedAd?.title ?? "")» будет удалено без возможности восстановления.")
            }
        }
    }

    @MainActor
    private func loadMyAds() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let snapshot = try await database
                .collection("ads")
                .whereField("userId", isEqualTo: user.id)
                .getDocuments()

            myAds = snapshot.documents.compactMap { document in
                let data = document.data()

                guard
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

            errorMessage = nil

        } catch {
            errorMessage = "Не удалось загрузить объявления."
        }
    }

    @MainActor
    private func deleteSelectedAd() async {
        guard let ad = selectedAd else { return }

        guard ad.userId == user.id else {
            errorMessage = "Нельзя удалить чужое объявление."
            selectedAd = nil
            return
        }

        deletingAdID = ad.id
        errorMessage = nil

        defer {
            deletingAdID = nil
            selectedAd = nil
        }

        do {
            try await database
                .collection("ads")
                .document(ad.id)
                .delete()

            myAds.removeAll { $0.id == ad.id }

        } catch {
            errorMessage = "Не удалось удалить объявление. Попробуй ещё раз."
        }
    }
}

#Preview {
    ProfileView(
        user: AppUser(
            id: "test",
            email: "test@example.com",
            name: "Пользователь"
        ),
        onSignOut: {}
    )
}
