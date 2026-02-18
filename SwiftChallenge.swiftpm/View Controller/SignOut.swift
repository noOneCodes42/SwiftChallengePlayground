//
//  SignOut.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/16/26.
//

import Foundation
import RealmSwift

class SignOut {
    let realm = try! Realm()
    func signOut() {
        try! realm.write {
            realm.deleteAll()
        }
    }
}
