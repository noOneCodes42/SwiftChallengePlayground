//
//  SwiftUIView.swift
//  SwiftChallenge
//
//  Created by Neel Arora on 2/17/26.
//

import SwiftUI

struct UnableToLoad: View {
    var body: some View {
        ZStack{
            ColorScheme()
            VStack{
                Text("Unable to use this app")
                Text("Please make sure you have an Iphone 15+ or have IOS 26.0+ software system")
            }
        }
    }
}

#Preview {
    UnableToLoad()
}
