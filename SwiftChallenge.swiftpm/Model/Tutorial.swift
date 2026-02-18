//
//  Tutorial.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//

import Foundation
import RealmSwift

class Tutorial: Object, Identifiable{
    @Persisted var completed: Bool
}
