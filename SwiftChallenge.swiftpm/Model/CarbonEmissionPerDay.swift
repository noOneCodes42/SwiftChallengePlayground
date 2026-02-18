//
//  CarbonEmissionPerDay.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//

import Foundation
import RealmSwift
import SwiftData
class CarbonEmissionPerDay: Object, Identifiable{
    @Persisted var amount: Double = 0.0
    @Persisted var date: Date = Date()
}
