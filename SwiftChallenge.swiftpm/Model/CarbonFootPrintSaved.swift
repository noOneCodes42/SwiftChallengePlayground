//
//  CarbonFootPrintSaved.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/16/26.
//

import Foundation
import RealmSwift
class CarbonFootPrintSaved: Object, Identifiable{
    @Persisted var carbonFootPrintSaved: Double
}
