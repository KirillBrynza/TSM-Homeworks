
import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class CatalogViewModel: ObservableObject {

    @Published var ads: [Ad] = []

    @Published var searchText = ""
    @Published var selectedCategory = "Все"
    @Published var minPrice = ""
    @Published var maxPrice = ""

    @Published var isLoading = false
    @Published var errorMessage: String?

    let categories = [
        "Все",
        "Легковые",
        "Мото",
        "Коммерческий транспорт",
        "Спецтехника"
    ]

    private let repository = AdRepository()
    private var lastDocument: DocumentSnapshot?
    private var hasMoreAds = true

    var filteredAds: [Ad] {
        ads.filter { ad in

            let search = searchText.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            let matchesSearch = search.isEmpty ||
                ad.title.localizedCaseInsensitiveContains(search)

            let matchesCategory = selectedCategory == "Все" ||
                ad.category == selectedCategory

            let minimum = Double(
                minPrice.replacingOccurrences(of: ",", with: ".")
            )

            let maximum = Double(
                maxPrice.replacingOccurrences(of: ",", with: ".")
            )

            let matchesMinPrice = minimum.map {
                ad.price >= $0
            } ?? true

            let matchesMaxPrice = maximum.map {
                ad.price <= $0
            } ?? true

            return matchesSearch &&
                matchesCategory &&
                matchesMinPrice &&
                matchesMaxPrice
        }
    }

    func clearFilters() {
        searchText = ""
        selectedCategory = "Все"
        minPrice = ""
        maxPrice = ""
    }

    func loadAds() async {
        guard !isLoading, hasMoreAds else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            let result = try await repository.fetchAds(
                limit: 10,
                after: lastDocument
            )

            ads.append(contentsOf: result.0)
            lastDocument = result.1
            hasMoreAds = result.0.count == 10

        } catch {
            errorMessage = "Не удалось загрузить объявления"
        }
    }

    func refresh() async {
        ads = []
        lastDocument = nil
        hasMoreAds = true

        await loadAds()
    }
}
