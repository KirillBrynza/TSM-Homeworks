
import Foundation
import FirebaseFirestore

final class AdRepository {
    
    private let database = Firestore.firestore()
    
    func fetchAds(
        limit: Int = 10,
        after lastDocument: DocumentSnapshot? = nil
    ) async throws -> ([Ad], DocumentSnapshot?) {
        
        var query: Query = database
            .collection("ads")
            .order(by: "createdAt", descending: true)
            .limit(to: limit)
        
        if let lastDocument {
            query = query.start(afterDocument: lastDocument)
        }
        
        let snapshot = try await query.getDocuments()
        
        let ads = snapshot.documents.compactMap { document -> Ad? in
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
        
        return (ads, snapshot.documents.last)
    }
}
