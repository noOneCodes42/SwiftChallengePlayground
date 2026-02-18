//
//  RealMeanView.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 9/7/25.
//

import SwiftUI
import RealmSwift
@available(iOS 26.0, *)
struct MainView: View {
    @ObservedResults(RealmStructure.self) var countries
    @ObservedResults(Tutorial.self) var tutorial
    var body: some View {
        Group{
            if !countries.isEmpty{
                if !tutorial.isEmpty{
                    MainTabView()
                        .preferredColorScheme(.light)
                } else {
                    TutorialView()
                }
            } else {
                ContentView()
                    .preferredColorScheme(.dark)
            }
        }
    }
    
}

#Preview {
    if #available(iOS 26.0, *) {
        MainView()
    } else {
        UnableToLoad()
    }
}
