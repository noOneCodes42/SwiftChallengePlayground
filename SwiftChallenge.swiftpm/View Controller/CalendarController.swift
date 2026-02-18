//
//  CalendarController.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//

import Foundation
import RealmSwift

@available(iOS 17, *)
class CalendarController: ObservableObject {
    @Published var today: CalendarRealmModel?
    @Published var weekStartDate: Date = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    let realm = try! Realm()
    
    func fetchToday() {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!
        let logs = realm.objects(CalendarRealmModel.self).where {
            $0.date >= startOfDay && $0.date < endOfDay
        }
        today = logs.first
    }
    
    func getAllDays(for date: Date) -> CalendarRealmModel? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!
        let logs = realm.objects(CalendarRealmModel.self).where {
            $0.date >= startOfDay && $0.date < endOfDay
        }
        return logs.first
    }
    
    func addData(name modelName: String, saved: Double, on date: Date) {
        // Set the date to the end of the day (23:59:59)
        var components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        components.hour = 23
        components.minute = 59
        components.second = 59
        guard let endOfDay = Calendar.current.date(from: components) else {
            print("Failed to compute end of day")
            return
        }
        
        // Compute start and end of day for checking
        let startOfDay = Calendar.current.startOfDay(for: date)
        let endOfDayCheck = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!
        
        // Check if a log already exists for this day
        if let existingLog = realm.objects(CalendarRealmModel.self).where({
            $0.date >= startOfDay && $0.date < endOfDayCheck
        }).first {
            // Update existing log
            do {
                try realm.write {
                    existingLog.carbonSaved = saved
                    existingLog.modelName = modelName
                    existingLog.date = endOfDay
                }
            } catch {
                print("Unable to update existing log:", error)
            }
        } else {
            // Create new log
            do {
                try realm.write {
                    
                    let newLog = CalendarRealmModel()
                    newLog.carbonSaved = saved
                    newLog.date = endOfDay
                    newLog.modelName = modelName
                    realm.add(newLog)
                }
            } catch {
                print("Unable to write new log:", error)
            }
        }
    }

}
