
import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import PhotosUI
import UIKit

struct CreateAdView: View {

    @State private var title = ""
    @State private var description = ""
    @State private var price = ""
    @State private var category = "Легковые"
    @State private var city = ""

    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var photoData: [Data] = []

    @State private var isLoadingPhotos = false
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var showSuccess = false

    private let categories = [
        "Легковые",
        "Мото",
        "Коммерческий транспорт",
        "Спецтехника"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Фотографии автомобиля") {
                    PhotosPicker(
                        selection: $selectedPhotos,
                        maxSelectionCount: 5,
                        matching: .images
                    ) {
                        Label(
                            "Выбрать фотографии",
                            systemImage: "photo.on.rectangle.angled"
                        )
                        .foregroundStyle(AppColors.primary)
                    }
                    .disabled(isLoadingPhotos || isSaving)

                    if isLoadingPhotos {
                        ProgressView("Загрузка фотографий...")
                    }

                    if !photoData.isEmpty {
                        ScrollView(.horizontal) {
                            HStack(spacing: 10) {
                                ForEach(
                                    Array(photoData.enumerated()),
                                    id: \.offset
                                ) { index, data in
                                    if let image = UIImage(data: data) {
                                        ZStack(alignment: .topTrailing) {
                                            Image(uiImage: image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 110, height: 90)
                                                .clipShape(
                                                    RoundedRectangle(cornerRadius: 10)
                                                )

                                            Button {
                                                removePhoto(at: index)
                                            } label: {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundStyle(.white, .red)
                                                    .font(.title3)
                                            }
                                            .padding(4)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 5)
                        }

                        Text("Выбрано фотографий: \(photoData.count) из 5")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Информация об автомобиле") {
                    TextField("Например, BMW 320d 2018", text: $title)

                    TextField(
                        "Описание автомобиля",
                        text: $description,
                        axis: .vertical
                    )
                    .lineLimit(3...5)

                    Picker("Категория", selection: $category) {
                        ForEach(categories, id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }
                }

                Section("Цена и местоположение") {
                    TextField("Цена в BYN", text: $price)
                        .keyboardType(.decimalPad)

                    TextField("Город", text: $city)
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }

                Section {
                    Button {
                        Task {
                            await publishAd()
                        }
                    } label: {
                        HStack {
                            Spacer()

                            if isSaving {
                                ProgressView()
                            } else {
                                Text("Опубликовать объявление")
                                    .fontWeight(.semibold)
                            }

                            Spacer()
                        }
                    }
                    .disabled(isSaving || isLoadingPhotos)
                    .foregroundStyle(AppColors.primary)
                }
            }
            .navigationTitle("Новое объявление")
            .onChange(of: selectedPhotos) { _, newItems in
                Task {
                    await loadSelectedPhotos(newItems)
                }
            }
            .alert("Готово!", isPresented: $showSuccess) {
                Button("Отлично", role: .cancel) {}
            } message: {
                Text("Объявление успешно опубликовано.")
            }
        }
    }

    private func loadSelectedPhotos(_ items: [PhotosPickerItem]) async {
        isLoadingPhotos = true
        defer { isLoadingPhotos = false }

        var loadedData: [Data] = []

        for item in items {
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                      let image = UIImage(data: data),
                      let compressedData = image.jpegData(compressionQuality: 0.7)
                else {
                    continue
                }

                loadedData.append(compressedData)
            } catch {
                continue
            }
        }

        photoData = loadedData
    }

    private func removePhoto(at index: Int) {
        guard photoData.indices.contains(index) else { return }

        photoData.remove(at: index)

        if selectedPhotos.indices.contains(index) {
            selectedPhotos.remove(at: index)
        }
    }

    private func publishAd() async {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPrice = price.replacingOccurrences(of: ",", with: ".")

        guard
            !cleanTitle.isEmpty,
            !cleanDescription.isEmpty,
            !cleanCity.isEmpty,
            let adPrice = Double(cleanPrice),
            adPrice > 0
        else {
            errorMessage = "Заполни все поля и укажи корректную цену."
            return
        }

        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Необходимо войти в аккаунт."
            return
        }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        var savedImageNames: [String] = []

        do {
            for image in photoData {
                let imageName = try LocalAdImageStore.save(image)
                savedImageNames.append(imageName)
            }

            let data: [String: Any] = [
                "title": cleanTitle,
                "description": cleanDescription,
                "price": adPrice,
                "category": category,
                "city": cleanCity,
                "userId": userId,
                "createdAt": Timestamp(date: Date()),
                "imageURLs": savedImageNames
            ]

            try await Firestore.firestore()
                .collection("ads")
                .addDocument(data: data)

            title = ""
            description = ""
            price = ""
            city = ""
            photoData = []
            selectedPhotos = []

            showSuccess = true

        } catch {
            for imageName in savedImageNames {
                LocalAdImageStore.delete(imageName)
            }

            errorMessage = "Не удалось опубликовать объявление. Попробуй ещё раз."
        }
    }
}

// Локальное хранилище фотографий объявлений
enum LocalAdImageStore {

    private static var directoryURL: URL {
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        return documents.appendingPathComponent("AdImages", isDirectory: true)
    }

    static func save(_ data: Data) throws -> String {
        try FileManager.default.createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )

        let fileName = "\(UUID().uuidString).jpg"
        let fileURL = directoryURL.appendingPathComponent(fileName)

        try data.write(to: fileURL, options: .atomic)

        return fileName
    }

    static func imageURL(for fileName: String) -> URL {
        directoryURL.appendingPathComponent(fileName)
    }

    static func delete(_ fileName: String) {
        let fileURL = imageURL(for: fileName)
        try? FileManager.default.removeItem(at: fileURL)
    }
}

#Preview {
    CreateAdView()
}
