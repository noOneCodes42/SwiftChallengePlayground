//
//  Coin.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 11/25/25.
//

import Foundation
import RealmSwift
class CoinStorage: Object, Identifiable{
//    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var amount: Int
}

