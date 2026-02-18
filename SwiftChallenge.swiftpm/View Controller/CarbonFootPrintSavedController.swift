//
//  CarbonFootPrintSavedController.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/16/26.
//

import Foundation
import RealmSwift
class CarbonFootPrintSavedController: ObservableObject {
    @Published var carbonFootPrintSaved = 0.0
    let realm = try! Realm()
    
    init() {
        loadAmount()
    }

    func loadAmount() {
        if let coin = realm.objects(CarbonFootPrintSaved.self).first {
            carbonFootPrintSaved = coin.carbonFootPrintSaved
        } else {
            carbonFootPrintSaved = 0
        }
    }
    func addAmount(coinAmount: Double){
        if let existing = realm.objects(CarbonFootPrintSaved.self).first{
            try! realm.write{
                existing.carbonFootPrintSaved += coinAmount
                carbonFootPrintSaved = existing.carbonFootPrintSaved
            }
        } else {
            let newAmount = CarbonFootPrintSaved()
            newAmount.carbonFootPrintSaved = coinAmount
            do {
                try realm.write{
                    realm.add(newAmount)
                }
                carbonFootPrintSaved = coinAmount
            } catch{
                
                print("error occured")
            }
        }
    }
//    func updateTotalAmount(coinAmount: Double) {
//        if let existing = realm.objects(CarbonFootPrintSaved.self).first {
//            if coinAmount > carbonFootPrintSaved {
//                try! realm.write {
//                    existing.carbonFootPrintSaved = coinAmount
//                   carbonFootPrintSaved =  existing.carbonFootPrintSaved
//                }
//            } else {
//                
//            }
//
//        } else {
//            let newAmount = CarbonFootPrintSaved()
//            newAmount.carbonFootPrintSaved = coinAmount
//            try! realm.write {
//                realm.add(newAmount)
//            }
//            carbonFootPrintSaved = coinAmount
//        }
//    }
    func delete() {
        if let existing = realm.objects(CarbonFootPrintSaved.self).first {
            try! realm.write {
                realm.delete(existing)
            }
        }
    }
   
}
