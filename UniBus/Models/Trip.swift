//
//  Trip.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import Foundation

// MARK: - Trip
nonisolated enum TripPhase: String, Codable, Hashable, Sendable
{
    case schedules;
    case boarding;
    case onTheWay;
    case completed; // This tip is finished / journey expired / gone
    case cancelled;
}

nonisolated enum TripSource: String, Codable, Hashable, Sendable
{
    case official; // manager assigned
    case crowdReported; // "no offical assignment"
}

nonisolated struct Trip: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<Trip>;
    
    let id: ID;
    let universityId: University.ID;
    
    var day: CalendarDay;
    var scheduleEntryId: ScheduleEntry.ID?;
    var busId: Bus.ID;
    var routeId: Route.ID?; // nil until route is confirmed from student reports
    var driverId: Driver.ID?;
    var direction: TripDirection?;
    var pickupSpotId: PickupSpot.ID?;
    var source: TripSource;
    var scheduledDeparture: Date;
    var actualDeparture: Date?;
    var actualArrival: Date?;
    var phase: TripPhase;
    var seatLevel: SeatLevel?;
    var seatLevelUpdatedAt: Date?;
    var reportCount: Int;
}
