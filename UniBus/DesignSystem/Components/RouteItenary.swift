//
//  RouteItenary.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import SwiftUI

struct RouteItenary: View
{
    let route: Route
    let stopsLookup: [Stop.ID: Stop]
    let departureTime: Date
    
    private var orderedStops: [RouteStop] {
        route.stops.sorted { $0.sequence < $1.sequence }
    }
    
    private func currentStopId(at now: Date) -> Stop.ID?
    {
        guard let first = orderedStops.first, let last = orderedStops.last else { return nil }
        
        let startTime = departureTime.addingTimeInterval(TimeInterval(first.offsetMinutes * 60))
        let endTime = departureTime.addingTimeInterval(TimeInterval(last.offsetMinutes * 60))
        
        /// Only highlight a stop while the trip is actively in progress
        guard now >= startTime && now <= endTime else { return nil }
        
        return orderedStops.last {
            stop in
            let stopTime = departureTime.addingTimeInterval(TimeInterval(stop.offsetMinutes * 60))
            return stopTime <= now
        }?.stopId
    }
    
    private func offsetLabel(at index: Int) -> String
    {
        if index == 0 { return "Start" }
        let delta = orderedStops[index].offsetMinutes - orderedStops[index - 1].offsetMinutes
        
        return "+\(delta) min"
    }
    
    var body: some View
    {
        TimelineView(.periodic(from: .now, by: 30))
        {
            context in
            let activeStopId = currentStopId(at: context.date)
            
            VStack
            {
                ForEach(Array(orderedStops.enumerated()), id: \.element.stopId)
                {
                    index, routeStop in
                    let isLast = index == orderedStops.count - 1
                    let estimatedTime = departureTime.addingTimeInterval(TimeInterval(routeStop.offsetMinutes * 60))
                    let isActive = routeStop.stopId == activeStopId
                    
                    HStack
                    {
                        VStack
                        {
                            ZStack
                            {
                                Circle()
                                    .fill(isActive ? AppColor.primary : AppColor.surface)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Circle()
                                            .stroke(AppColor.primary, lineWidth: 1)
                                    )
                                
                                Text("\(routeStop.sequence)")
                                    .font(AppFont.captionStrong)
                                    .foregroundColor(isActive ? AppColor.surface : AppColor.primary)
                            }
                            
                            if !isLast
                            {
                                Rectangle()
                                    .fill(AppColor.primary.opacity(0.5))
                                    .frame(width: Spacing.xs, height: Spacing.sm)
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: Spacing.xs)
                        {
                            Text(stopsLookup[routeStop.stopId]?.name ?? "Unknown Stop")
                                .font(AppFont.headline)

                            Text(offsetLabel(at: index))
                                .font(AppFont.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Text(estimatedTime, format: .dateTime.hour(.defaultDigits(amPM: .omitted)).minute(.twoDigits))
                            .font(AppFont.body)

                    }
                    
                }
            }
        }
    }
}

#Preview {
    let simulatedDeparture = Date.now.addingTimeInterval(-33 * 60) // creating a departure date past 33 min as we dont have any mock data for time yet
    RouteItenary(route: MockData.route("R8"),
                 stopsLookup: MockData.stopById,
                 departureTime: simulatedDeparture)
}
