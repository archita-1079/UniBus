//
//  BusOnTheWayDetailScreen.swift
//  UniBus
//
//  Created by Archita Babbar on 05/12/26.
//

import SwiftUI

struct StudentOnTheWayData: Identifiable
{
    let id = UUID()
    
    let busNumber: Int
    let route: Route
    let busStatus: Status
    let seatCapacity: Capacity?
    let estimatedTime: TimeOfDay
    
    init(
        busNumber: Int,
        route: Route,
        busStatus: Status,
        seatCapacity: Capacity? = nil,
        estimatedTime: TimeOfDay
    ) {
        self.busNumber = busNumber
        self.route = route
        self.busStatus = busStatus
        self.seatCapacity = seatCapacity
        self.estimatedTime = estimatedTime
    }
}

struct BusOnTheWayDetailScreen: View
{
    let data: StudentOnTheWayData = StudentOnTheWayData(
        busNumber: 24,
        route: MockData.route("R5"),
        busStatus: .ontheway,
        estimatedTime: TimeOfDay(hour: 7, minute: 28)
    )
    
    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            Text("Bus \(data.busNumber)")
                .screenTitle();
            
            HStack
            {
                VStack(alignment: .leading)
                {
                    Text("Reaches \(data.route.name.components(separatedBy: "→").last!)")
                        .foregroundStyle(AppColor.textSecondary)
                        .font(AppFont.caption)
                    
                    Text("\(data.estimatedTime.scheduleText)")
                        .font(AppFont.title)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Tag(text: data.busStatus.label, type: .secondary)
            }
            .cardStyle()
            
            RouteMap(route: data.route, isInteractive: true)
            
            let simulatedDeparture = Date.now.addingTimeInterval(-33 * 60)
            RouteItenary(
                route: data.route,
                stopsLookup: MockData.stopById,
                departureTime: simulatedDeparture
            )
            
            
            Spacer()
        }
        .screenStyle()
    }
}

#Preview
{
    BusOnTheWayDetailScreen()
}
