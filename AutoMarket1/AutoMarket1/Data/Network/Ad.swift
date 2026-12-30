
import Foundation

struct Ad: Identifiable {

    let id: String
    let title: String
    let description: String
    let price: Double
    let category: String
    let city: String
    let userId: String
    let createdAt: Date

    var imageURLs: [String] = []

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.maximumFractionDigits = 0

        return "\(formatter.string(from: NSNumber(value: price)) ?? "0") BYN"
    }
}
