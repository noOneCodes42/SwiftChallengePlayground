import Foundation
import RealmSwift

class CoinViewController: ObservableObject {
    @Published var currentAmount: Int = 0
    let realm = try! Realm()
    
    init() {
        loadAmount()
    }

    func loadAmount() {
        if let coin = realm.objects(CoinStorage.self).first {
            currentAmount = coin.amount
        } else {
            currentAmount = 0
        }
    }

    func addCoinToRealm(amount: Int) {
        if let existing = realm.objects(CoinStorage.self).first {
            try! realm.write {
                existing.amount += amount
                currentAmount = existing.amount
            }
        } else {
            let cointAmount = CoinStorage()
            cointAmount.amount = amount
            try! realm.write {
                realm.add(cointAmount)
            }
            currentAmount = amount
        }
    }
    
    func deleteCoinFromRealm(amount: Int) {
        if let existingAmount = realm.objects(CoinStorage.self).first {
            try! realm.write {
                existingAmount.amount -= amount
                currentAmount = existingAmount.amount
            }
        }
        // No carbon update here — spending coins doesn't affect footprint
    }

    func removeCoinFromRealm(amount: Int) -> Bool {
        if let existing = realm.objects(CoinStorage.self).first {
            try! realm.write {
                existing.amount -= amount
                currentAmount = existing.amount
            }
            return true
        } else {
            return false
        }
        // No carbon update here either — same reason
    }

    func delete() {
        if let existing = realm.objects(CoinStorage.self).first {
            try! realm.write {
                realm.delete(existing)
            }
        }
    }
}
