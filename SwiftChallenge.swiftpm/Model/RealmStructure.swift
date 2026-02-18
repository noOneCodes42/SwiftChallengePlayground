//
//  RealmStructure.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 9/2/25.
//

import Foundation
import RealmSwift
class RealmStructure: Object, Identifiable{
//    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var country: String
}
