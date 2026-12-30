import UIKit
import SwiftUI

struct AdCardView: View {

    let ad: Ad

    @StateObject private var favorites = FavoritesManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            ZStack(alignment: .topTrailing) {

                Group {
                    if let imageName = ad.imageURLs.first {
                        let imageURL = LocalAdImageStore.imageURL(for: imageName)

                        if let uiImage = UIImage(contentsOfFile: imageURL.path) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            placeholderImage
                        }
                    } else {
                        placeholderImage
                    }
                }
                .frame(height: 110)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    favorites.toggleFavorite(ad.id)
                } label: {
                    Image(
                        systemName: favorites.isFavorite(ad.id)
                            ? "heart.fill"
                            : "heart"
                    )
                    .font(.system(size: 20))
                    .foregroundStyle(
                        favorites.isFavorite(ad.id) ? .red : .gray
                    )
                    .padding(9)
                    .background(.white.opacity(0.9))
                    .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(8)
            }

            Text(ad.title)
                .font(.headline)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(ad.formattedPrice)
                .font(.title3.bold())
                .foregroundStyle(AppColors.primary)

            Label(ad.city, systemImage: "location")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Text(ad.category)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(AppColors.lightBlue)
                .clipShape(Capsule())
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var placeholderImage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.lightBlue)

            Image(systemName: "car.side.fill")
                .font(.system(size: 45))
                .foregroundStyle(AppColors.primary)
        }
    }
}

#Preview {
    AdCardView(
        ad: Ad(
            id: "test",
            title: "BMW 320d 2018",
            description: "Отличное состояние",
            price: 18500,
            category: "Легковые",
            city: "Минск",
            userId: "test",
            createdAt: Date()
        )
    )
}
