//
//  File.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//

import Foundation
import RealmSwift
class TutorialController: ObservableObject{
    let realm = try! Realm()
    func addValue(){
        do{
            let tutorialFinished = Tutorial()
            tutorialFinished.completed = true
            try realm.write{
                realm.add(tutorialFinished)
            }
        } catch{
            print("Unable to write to realm")
        }
    }
}
