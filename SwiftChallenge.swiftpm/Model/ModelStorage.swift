// ModelStorage.swift
// Updated with uniqueID to track individual model instances

import RealmSwift
import Foundation

class ModelStorage: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: ObjectId
    @Persisted var modelName: String = ""
    @Persisted var uniqueID: String = ""
    @Persisted var modelXAxis: Float = 0.0
    @Persisted var modelYAxis: Float = 0.0
    @Persisted var modelZAxis: Float = 0.0
    @Persisted var modelScale: Float = 0.03
}
