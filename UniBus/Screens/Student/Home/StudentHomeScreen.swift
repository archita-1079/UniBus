//
//  StudentHome.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import SwiftUI
import Foundation

struct StudentHomeScreen: View
{
    @State private var notificationCount = 0
    
    private let hour = Calendar.current.component(.hour, from: Date.now)

    private var currentTime: String {
        Date.now.formatted(date: .omitted, time: .shortened) }
    
    private var timeOfDay: String
    {
        switch(hour)
        {
        case 5..<12 :
            return "Morning"
        case 12..<17 :
            return "Afternoon"
        case 17..<20 :
            return "Evening"
        default :
            return "Night"
        }
    }
    
    private var isGoingHome: Bool { (13...18).contains(hour)}
    
   
    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            HStack
            {
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text( "\(timeOfDay) : \(currentTime) ")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                    
                    Text(isGoingHome ? "Going Home" : "Going Campus")
                        .font(AppFont.largeTitle)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Button {
                    
                } label: {
                    
                    NavigationLink(value: StudentRoute.alert)
                    {
                        ZStack(alignment: .topTrailing)
                        {
                            Circle()
                                .fill(AppColor.warningTint)
                                .frame(width: 40)
                                .overlay {
                                    Image(systemName: "bell")
                                        .foregroundColor(AppColor.textPrimary)
                                        .scaledToFill()
                                }
                            if notificationCount > 0
                            {
                                Text( notificationCount > 99 ? "99+" : "\(notificationCount)")
                                    .font(AppFont.caption)
                                    .foregroundColor(AppColor.surface)
                                    .padding(6)
                                    .background(AppColor.danger)
                                    .clipShape( Circle())
                                    .offset( x: 7, y: -9)
                            }
                        }
                    }
                }
            }
            
            
            
            Section
            {
                NavigationLink(value: StudentRoute.busontheway)
                {
                    BusCard(busNumber: 14, busStatus: .ontheway, route: "Rajpur Road -> Campus")
                }
            } header: {
                Text("On The Way")
                    .font(AppFont.captionStrong)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Section
            {
                NavigationLink(value: StudentRoute.busboarding)
                {
                    BusCard(busNumber: 14, busStatus: .boarding, route: "Rajpur Road -> Campus")
                }
            } header: {
                Text("Boarding")
                    .font(AppFont.captionStrong)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Section
            {
                NavigationLink(value: StudentRoute.busgone)
                {
                    BusCard(busNumber: 14, busStatus: .gone, route: "Rajpur Road -> Campus")
                }
            } header: {
                Text("Journey Expired")
                    .font(AppFont.captionStrong)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Spacer()
            
            HStack{
                Spacer()
                
                NavigationLink(value: StudentRoute.addbusinfo)
                {
                    CButton(text: "Add Bus Info", type: .accent, action: {() -> Void in }, icon: "plus", fullWidth: false)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding();
    }
}

#Preview
{
    StudentHomeScreen()
}
