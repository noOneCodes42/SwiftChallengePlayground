//
//  Swift_International_Challenge_P1App.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 8/6/25.
//

import SwiftUI
import RealmSwift

@main
struct Swift_International_Challenge_P1App: SwiftUI.App {
    @StateObject private var coinController = CoinViewController()
    @StateObject private var amountOfCarbonSaved = CarbonFootPrintSavedController()
    @StateObject private var dailyCarbonSaved = CarbonEmissionDailyController()
    init() {
        let config = Realm.Configuration(
            schemaVersion: 1,
            deleteRealmIfMigrationNeeded: true
        )
        Realm.Configuration.defaultConfiguration = config
    }
    var body: some Scene {
        WindowGroup {
            
            if #available(iOS 26.0, *) {
                MainView()
                    .environmentObject(coinController)
                    .environmentObject(amountOfCarbonSaved)
                    .environmentObject(dailyCarbonSaved)
            } else {
                UnableToLoad()
            }
            
            
        }
        
    }
    
    
}
