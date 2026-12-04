//
//  StudentTabView.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct StudentTabView: View
{
    
    var body: some View {
        TabView {
            StudentHomeScreen()
                .tabItem { Label("Home", systemImage: "bus.fill") }
            StudentProfileScreen()
                .tabItem { Label("Profile", systemImage: "person.circle") }
        }
        .tint(AppColor.primary)
    }
}



#Preview
{
    StudentTabView()
}
