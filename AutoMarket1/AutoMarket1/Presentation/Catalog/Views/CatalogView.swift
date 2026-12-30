
import SwiftUI

struct CatalogView: View {

    @StateObject private var viewModel = CatalogViewModel()
    @StateObject private var searchHistory = SearchHistoryManager.shared

    @State private var searchTask: Task<Void, Never>?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Auto Market")
                            .font(.title.bold())
                            .foregroundStyle(AppColors.primary)

                        Text("Найди свой автомобиль")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "car.side.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(AppColors.primary)
                }
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(AppColors.primary)

                        TextField(
                            "Марка или модель автомобиля",
                            text: $viewModel.searchText
                        )
                        .textInputAutocapitalization(.never)
                        .onChange(of: viewModel.searchText) { _, newValue in
                            searchTask?.cancel()

                            let query = newValue.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )

                            guard !query.isEmpty else { return }

                            searchTask = Task {
                                try? await Task.sleep(for: .seconds(1))

                                guard !Task.isCancelled else { return }

                                await MainActor.run {
                                    searchHistory.add(query)
                                }
                            }
                        }

                        if !viewModel.searchText.isEmpty {
                            Button {
                                viewModel.searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    if !searchHistory.queries.isEmpty &&
                        viewModel.searchText.isEmpty {

                        HStack {
                            Text("Недавние запросы")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Spacer()

                            Button("Очистить") {
                                searchHistory.clear()
                            }
                            .font(.caption)
                            .foregroundStyle(AppColors.primary)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(searchHistory.queries, id: \.self) { query in
                                    Button {
                                        viewModel.searchText = query
                                    } label: {
                                        Label(query, systemImage: "clock")
                                            .font(.caption)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 7)
                                            .background(AppColors.lightBlue)
                                            .foregroundStyle(AppColors.primary)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Категории")
                        .font(.headline)
                        .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(viewModel.categories, id: \.self) { category in
                                Button {
                                    viewModel.selectedCategory = category
                                } label: {
                                    Text(category)
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 9)
                                        .background(
                                            viewModel.selectedCategory == category
                                            ? AppColors.primary
                                            : Color(.secondarySystemBackground)
                                        )
                                        .foregroundStyle(
                                            viewModel.selectedCategory == category
                                            ? .white : .primary
                                        )
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Цена, BYN")
                        .font(.headline)

                    HStack(spacing: 12) {
                        TextField("От", text: $viewModel.minPrice)
                            .keyboardType(.decimalPad)
                            .padding(12)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        TextField("До", text: $viewModel.maxPrice)
                            .keyboardType(.decimalPad)
                            .padding(12)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.horizontal)

                HStack {
                    Text("Найдено: \(viewModel.filteredAds.count)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Button {
                        viewModel.clearFilters()
                    } label: {
                        Text("Сбросить фильтры")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.primary)
                    }
                }
                .padding(.horizontal)

                if let error = viewModel.errorMessage {
                    VStack(spacing: 8) {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.footnote)

                        Button {
                            Task {
                                await viewModel.refresh()
                            }
                        } label: {
                            Text("Повторить")
                                .foregroundStyle(AppColors.primary)
                        }
                    }
                }

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(viewModel.filteredAds) { ad in
                            AdCardView(ad: ad)
                                .onAppear {
                                    if ad.id == viewModel.ads.last?.id {
                                        Task {
                                            await viewModel.loadAds()
                                        }
                                    }
                                }
                        }
                    }
                    .padding(.horizontal)

                    if viewModel.isLoading {
                        ProgressView()
                            .tint(AppColors.primary)
                            .padding()
                    }

                    if viewModel.filteredAds.isEmpty &&
                        !viewModel.isLoading {
                        ContentUnavailableView(
                            "Ничего не найдено",
                            systemImage: "car",
                            description: Text(
                                "Попробуй изменить параметры поиска"
                            )
                        )
                        .padding(.top, 30)
                    }
                }
                .refreshable {
                    await viewModel.refresh()
                }
            }
            .padding(.top, 12)
            .navigationBarHidden(true)
            .task {
                await viewModel.loadAds()
            }
        }
    }
}

#Preview {
    CatalogView()
}
