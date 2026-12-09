//
//  BusGoneDetailScreen.swift
//  UniBus
//
//  Created by Archita Babbar on 05/12/26.
//

import SwiftUI

struct GoneTripData: Identifiable
{
    let id = UUID()
    
    let route: Route
    let goneBusTimeStart: TimeOfDay
    let goneBusTimeEnd: TimeOfDay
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

struct BusGoneDetailScreen: View
{
    @State
    private var isBusNotification: Bool = false
    
    var goneData: GoneTripData = GoneTripData(
        route: MockData.route("R8"),
        goneBusTimeStart: TimeOfDay(hour: 11, minute: 00),
        goneBusTimeEnd: TimeOfDay(hour: 11, minute: 45))
    var upcomingData: [UpcomingTripData] = [
        UpcomingTripData(
            busNumber: 24,
            busStatus: .ontheway,
            estimatedArrival: TimeOfDay(hour: 12, minute: 50)),
        UpcomingTripData(
            busNumber: 18,
            busStatus: .boarding,
            estimatedDeparture: TimeOfDay(hour: 7, minute: 30),
            pickup: MockData.pickupSpot("Hill University") )]
    
    
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
                Text("Journey Expired")
                    .screenTitle();
            
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                Circle()
                    .foregroundStyle(AppColor.textSecondary.opacity(0.3))
                    .frame(width: 40)
                    .overlay
                    {
                        Image(systemName: "checkmark")
                    }
                Text("This trip has finished")
                    .font(AppFont.headline)
                Text("Left \(goneData.goneBusTimeStart.scheduleText) • Reached \(goneData.route.name.components(separatedBy: " ").last!) at \(goneData.goneBusTimeEnd.scheduleText)")
                    .font(AppFont.caption)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle(background: AppColor.background)
            
            Section
            {
                    ForEach(upcomingData)
                    {
                        data in
                        switch data.busStatus
                        {
                        case .ontheway:
                                BusCard(busNumber: data.busNumber, busStatus: .ontheway, time: data.estimatedArrival)
                        case .boarding:
                            BusCard(busNumber: data.busNumber, busStatus: .boarding, time: TimeOfDay(hour: 7, minute: 30), pickUp: data.pickup?.name)
                        case .gone: Group{}
                        }
                    }
                
            } header: {
                Text("Next buses from \(goneData.route.name.components(separatedBy: " ").last!)".uppercased())
                    .font(AppFont.caption)
            }
            
            CToggle(isOn: $isBusNotification,
                    title: "Remind me before the next bus",
                    subTitle: "Based on your saved timings",
                    background: AppColor.primaryTint)
            
            Spacer()
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.lg)
        .toolbar {
            ToolbarItem (placement: .topBarTrailing)
            {
                ShareLink(
                    item: "This bus reached campus by \(goneData.goneBusTimeEnd.scheduleText)"
                )
                {
                    Image(systemName: "square.and.arrow.up")
                }
                
            }
        }
    }
}

#Preview
{
    
    BusGoneDetailScreen()
}
