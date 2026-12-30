import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

final class FirebaseManager {
    
    static let shared = FirebaseManager()
    
    let auth: Auth
    let database: Firestore
    
    private init() {
        self.auth = Auth.auth()
        self.database = Firestore.firestore()
    }
}
