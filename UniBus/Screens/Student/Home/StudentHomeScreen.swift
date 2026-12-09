//
//  StudentHome.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import SwiftUI
import Foundation

struct StudentHomeData: Identifiable
{
    let id = UUID()
    
    let route: Route
    let hour = Calendar.current.component(.hour, from: Date.now)
    
    var currentTime: String {
        Date.now.formatted(date: .omitted, time: .shortened) }
    var timeOfDay: String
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
    var isGoingHome: Bool { (13...18).contains(hour)}
    
}

struct UpcomingTripData: Identifiable
{
    let id = UUID()

    let busNumber: Int
    let busStatus: Status
    let estimatedArrival: TimeOfDay?
    let estimatedDeparture: TimeOfDay?
    let pickup: PickupSpot?
    
    init(
        busNumber: Int,
        busStatus: Status,
        estimatedArrival: TimeOfDay? = nil,
        estimatedDeparture: TimeOfDay? = nil,
        pickup: PickupSpot? = nil)
    {
        self.busNumber = busNumber
        self.busStatus = busStatus
        self.estimatedArrival = estimatedArrival
        self.estimatedDeparture = estimatedDeparture
        self.pickup = pickup
    }
    
}

struct StudentHomeScreen: View
{
    @Environment(Router<StudentRoute>.self) private var router;
    
    @State private var notificationCount = 0
    
    var homeData: StudentHomeData = StudentHomeData(route: MockData.route("R7"))
    var busData: [UpcomingTripData] = [
        UpcomingTripData(
            busNumber: 12,
            busStatus: .ontheway,
            estimatedArrival: TimeOfDay(hour: 7, minute: 28)),
        UpcomingTripData(
            busNumber: 31,
            busStatus: .ontheway,
            estimatedArrival: TimeOfDay(hour: 12, minute: 00)),
        UpcomingTripData(
            busNumber: 18,
            busStatus: .boarding,
            estimatedDeparture: TimeOfDay(hour: 1, minute: 10),
            pickup: MockData.pickupSpot("Ground") ),
        UpcomingTripData(
            busNumber: 12,
            busStatus: .gone )]
    var reversedRoute: String {
        homeData.route.name
            .components(separatedBy: " ")
            .reversed()
            .joined(separator: " ")
    }
   
    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            HStack
            {
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text( "\(homeData.timeOfDay) : \(homeData.currentTime) ")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                    
                    Text(homeData.isGoingHome ? "Going Home" : "Going Campus")
                        .screenTitle();
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Button {
                    self.router.push(.alert)
                } label: {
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
            
           
            Label(
                homeData.isGoingHome ? homeData.route.name : reversedRoute,
                systemImage: "point.bottomleft.forward.to.point.topright.scurvepath"
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.lg)
            .background(AppColor.primaryTint)
            .cornerRadius(Radius.lg)
            .foregroundStyle(AppColor.primary)
            .font(AppFont.bodyStrong)
            
            Label(
                "Use my Current Location",
                systemImage: "dot.scope"
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.lg)
            .font(AppFont.captionStrong)
            
            
            
            let groupedData = Dictionary(grouping: busData, by: {$0.busStatus})
            
                    Section
                    {
                        ForEach(groupedData[.ontheway] ?? [])
                        { data in
                            NavigationLink(value: StudentRoute.busontheway)
                            {
                                BusCard(busNumber: data.busNumber, busStatus: .ontheway, time: data.estimatedArrival)
                            }
                        }
                    } header: {
                        Text("On The Way")
                            .font(AppFont.captionStrong)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Section
                    {
                        ForEach(groupedData[.boarding] ?? [])
                        { data in
                            NavigationLink(value: StudentRoute.busboarding(trip: MockData.trips.first!))
                            {
                                BusCard(busNumber: data.busNumber, busStatus: .boarding, time: TimeOfDay(hour: 7, minute: 30), pickUp: data.pickup?.name)
                            }
                        }
                    } header: {
                        Text("Boarding")
                            .font(AppFont.captionStrong)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    Section
                    {
                        ForEach(groupedData[.gone] ?? [])
                        { data in
                            NavigationLink(value: StudentRoute.busgone)
                            {
                                BusCard(
                                    busNumber: data.busNumber,
                                    busStatus: .gone,
                                    route: homeData.route.name
                                )
                            }
                        }
                    } header: {
                        Text("Journey Expired")
                            .font(AppFont.captionStrong)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
            
            Spacer()
            
            HStack{
                Spacer()
                
                CButton(
                    text: "Add Bus Info",
                    type: .accent,
                    action: {self.router.push(.addbusinfo)
                    },
                    icon: "plus",
                    fullWidth: false)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .padding();
    }
}

#Preview
{
    StudentHomeScreen()
        .environment(Router<StudentRoute>())
}
