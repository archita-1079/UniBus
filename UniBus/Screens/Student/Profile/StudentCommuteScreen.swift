//
//  StudentCommuteScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct StudentCommuteData: Identifiable
{
    let id = UUID()
    
    let route: Route
    let busNumber: Int
    let busScheduledTimeMorning: TimeOfDay
    let busScheduledTimeEvening: TimeOfDay
    let estimatedTimeMorning: TimeOfDay
    let estimatedTimeEvening: TimeOfDay
    let pickup: String
}

struct StudentCommuteScreen: View
{
    let data: StudentCommuteData
    
    private var returnRoute : String {
        let name = data.route.name.components(separatedBy: " ")
        return name.reversed().joined(separator: " ")
    }
    
    
    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            HStack
            {
                Text("Commute")
                    .screenTitle()
                
                CButton(
                    text: "",
                    type: .accent,
                    action: {() -> Void in},
                    icon: "bookmark",
                    fullWidth: false)
            }
            
            Section
            {
                VStack(alignment: .leading, spacing: Spacing.sm)
                {
                    Tag(
                        text: "Morning • \(data.busScheduledTimeMorning.scheduleText)" ,
                        type: .secondary
                    )
                    Text("\(data.route.name)")
                        .font(AppFont.headline)
                    Text("Bus \(data.busNumber) at \(data.estimatedTimeMorning.scheduleText)")
                        .font(AppFont.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
                
                VStack(alignment: .leading, spacing: Spacing.sm)
                {
                    Tag(
                        text: "Evening • \(data.busScheduledTimeEvening.scheduleText)" ,
                        type: .secondary
                    )
                    
                    
                    
                    Text(returnRoute)
                        .font(AppFont.headline)
                    Text("Bus \(data.busNumber) at \(data.estimatedTimeEvening.scheduleText) • \(data.pickup)")
                        .font(AppFont.caption)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
                
            } header: {
                Text("MY COMMUTE")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
        }
        .screenStyle()
    }
}

#Preview
{
    StudentCommuteScreen(
        data: StudentCommuteData(
            route: MockData.route("R6"),
            busNumber: 24,
            busScheduledTimeMorning: TimeOfDay(hour: 7, minute: 15),
            busScheduledTimeEvening: TimeOfDay(hour: 6, minute: 00),
            estimatedTimeMorning: TimeOfDay(hour: 7, minute: 28),
            estimatedTimeEvening: TimeOfDay(hour: 6, minute: 10),
            pickup: "Gate 2"
        )
    )
}
