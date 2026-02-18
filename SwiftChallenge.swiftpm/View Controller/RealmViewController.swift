//
//  RealmViewController.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 9/2/25.
//

import Foundation
import RealmSwift
class RealmViewController: ObservableObject {
    
    @Published var valueExists: Bool = false
    let realm = try! Realm()
    func writeToRealm(country: String){
        let countryOfOrigin = RealmStructure()
        countryOfOrigin.country = country
        
        try! realm.write {
            realm.add(countryOfOrigin)
        }
    }
    func deleteFromRealm(){
        if let countryToDelete = realm.objects(RealmStructure.self).first{
            try! realm.write{
                realm.delete(countryToDelete)
            }
        }
    }
    func nameOfCountry() -> String{
        return realm.objects(RealmStructure.self).first?.country ?? ""
    }
    
//    func objectExist() -> Bool{
//        if countries.isEmpty{
//            return false
//        } else {
//            return true
//        }
//    }
    
}
