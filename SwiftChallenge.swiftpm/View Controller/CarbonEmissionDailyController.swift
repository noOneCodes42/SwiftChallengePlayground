//
//  CarbonEmissionDailyController.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//

import Foundation
import RealmSwift
class CarbonEmissionDailyController: ObservableObject {
    @Published var amount: Double = 0.0
    let realm = try! Realm()
    
    init() {
        loadTodayAmount()
    }
    
    private func loadTodayAmount() {
        let todayStart = Calendar.current.startOfDay(for: Date())
        let tomorrowStart = Calendar.current.date(byAdding: .day, value: 1, to: todayStart)!
        
        if let existing = realm.objects(CarbonEmissionPerDay.self).where({
            $0.date >= todayStart && $0.date < tomorrowStart
        }).first {
            amount = existing.amount
        } else {
            amount = 0.0
        }
    }
    
    func addAmount(coinAmount: Double) {
        let todayStart = Calendar.current.startOfDay(for: Date())
        let tomorrowStart = Calendar.current.date(byAdding: .day, value: 1, to: todayStart)!
        
        if let existing = realm.objects(CarbonEmissionPerDay.self).where({
            $0.date >= todayStart && $0.date < tomorrowStart
        }).first {
            // same day → add
            try! realm.write {
                existing.amount += coinAmount
                amount = existing.amount
            }
        } else {
            // new day → create new entry that starts at coinAmount
            let newAmount = CarbonEmissionPerDay()
            newAmount.amount = coinAmount
            newAmount.date = todayStart
            
            do {
                try realm.write {
                    realm.add(newAmount)
                }
                amount = coinAmount
            } catch {
                print("Error occurred \(error.localizedDescription)")
            }
        }
    }
}
    