//
//  MainView.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 8/11/25.
//

import SwiftUI

@available(iOS 26.0, *)
struct MainTabView: View {
    var body: some View {
        
        TabView{
            HomeView()
                .tabItem{
                    Label("Home", systemImage: "house")
                }
            MainTaskView()
                .tabItem{
                    Label("Tasks", systemImage: "list.bullet.rectangle.portrait")
                }
            IslandView()
                .tabItem{
                    Label("Island", systemImage: "tree.circle")
                }

            ARTabView()
                .tabItem{
                    Label("AR View", systemImage: "snowflake")
                }
            StatisticsView()
                .tabItem{
                    Label("Statistics", systemImage: "chart.xyaxis.line")
                }
//            SignOutPage()
//                .tabItem{
//                    Label("Sign Out", systemImage: "door.right.hand.open")
//                }
                
        }
        .preferredColorScheme(.light)
        
    }
}

#Preview {
    if #available(iOS 26.0, *) {
        MainTabView()
    } else {
        UnableToLoad()
    }
}
