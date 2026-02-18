//
//  CalendarRealmModel.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//

import Foundation
import RealmSwift
class CalendarRealmModel: Object, Identifiable{
    @Persisted var modelName: String = "earth_intense"
    @Persisted var carbonSaved: Double = 0.0
    @Persisted var date: Date
}
