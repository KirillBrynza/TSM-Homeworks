
import Foundation
import Combine

final class SearchHistoryManager: ObservableObject {

    static let shared = SearchHistoryManager()

    @Published private(set) var queries: [String] = []

    private let storageKey = "searchHistory"

    private init() {
        queries = UserDefaults.standard.stringArray(forKey: storageKey) ?? []
    }

    func add(_ query: String) {
        let cleanQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanQuery.isEmpty else { return }

        queries.removeAll {
            $0.localizedCaseInsensitiveCompare(cleanQuery) == .orderedSame
        }

        queries.insert(cleanQuery, at: 0)

        if queries.count > 10 {
            queries = Array(queries.prefix(10))
        }

        save()
    }

    func clear() {
        queries.removeAll()
        save()
    }

    private func save() {
        UserDefaults.standard.set(queries, forKey: storageKey)
    }
}
