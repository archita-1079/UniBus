//
//  ViewData.swift
//  UniBus
//
//  Created by Super Charge 1 on 09/12/26.
//

import Foundation
import CoreLocation

// MARK: - Route with resolved stops
nonisolated struct RouteStopDetail: Identifiable, Hashable, Sendable
{
    let stop: Stop;
    let sequence: Int;
    let offsetMinutes: Int;
    
    var id: Int { self.sequence; }
    var stopId: Stop.ID { self.stop.id; }
    var name: String { self.stop.name; }
        var coordinate: CLLocationCoordinate2D? { self.stop.location?.coordinate; }
}

nonisolated struct RouteDetail: Identifiable, Hashable, Sendable
{
    let route: Route;
    let stops: [RouteStopDetail];
    
    var id: Route.ID { self.route.id; }
    var code: String { self.route.code; }
    var name: String { self.route.name; }
    var direction: TripDirection { self.route.direction; }
    
    var summary: String
    {
        guard let first = self.stops.first, let last = self.stops.last else { return "No stops"; }
        return "\(first.name) -> \(last.name) • \(self.stops.count) stops";
    }
    
    func contains(_ stopId: Stop.ID) -> Bool
    {
        return self.stops.contains { $0.stopId == stopId; }
    }
        
    init(route: Route, stopsById: [Stop.ID: Stop])
    {
        self.route = route;
        self.stops = route.stops
            .sorted { $0.sequence < $1.sequence; }
            .compactMap
            { rs in
                guard let stop = stopsById[rs.stopId] else { return nil; }
                return RouteStopDetail(stop: stop, sequence: rs.sequence, offsetMinutes: rs.offsetMinutes);
            };
    }
}

// MARK: - Trip with everything a card needs
nonisolated struct TripSummary: Identifiable, Hashable, Sendable
{
    var trip: Trip;
    var bus: Bus;
    var route: RouteDetail?; // nil until the route is known
    var live: LiveLocation?;
    
    var id: Trip.ID { self.trip.id; }
    var departure: Date { self.trip.scheduledDeparture; }
    var seatLevel: SeatLevel? { self.trip.seatLevel; }
    var reportCount: Int { self.trip.reportCount; }
    var direction: TripDirection? { self.trip.direction ?? self.route?.direction; }
    var title: String { "Bus \(self.bus.number)"; }
    var routeName: String { self.route?.name ?? "Route not confirmed yet"; }
    var routeSummary: String { self.route?.summary ?? "Students are still confirming where this bus goes"; }
    
    var isLive: Bool
    {
        guard .onTheWay == self.trip.phase, let live = self.live else { return false; }
        return live.isUpdated;
    }
    
    var isUnverified: Bool { .crowdReported == self.trip.source; }
    
    var delayMinutes: Int?
    {
        guard let actual = self.trip.actualDeparture else { return nil; }
        let minutes = Int(actual.timeIntervalSince(self.trip.scheduledDeparture) / 60);
        return minutes >= 5 ? minutes : nil;
    }
    
    var etaText: String
    {
        switch self.trip.phase
        {
        case .onTheWay:
            return "On the way";
        case .completed:
            return "Finished";
        case .cancelled:
            return "Cancelled";
        case .schedules, .boarding:
            let minutes = max(Int(self.departure.timeIntervalSinceNow / 60), 0);
            return minutes == 0 ? "Now" : "in \(minutes) min";
        }
    }
}

// MARK: - Manager: one row of the day's schedule
nonisolated struct ScheduleItem: Identifiable, Hashable, Sendable
{
    var entry: ScheduleEntry;
    var route: RouteDetail?;
    var buses: [Bus];
    var conflicts: [ScheduleConflict];
    
    var id: ScheduleEntry.ID { self.entry.id; }
    var needsAttention: Bool { self.buses.isEmpty || !self.conflicts.isEmpty; }
    
    /// "Bus 14 is booked twice at this time".
    var conflictMessage: String?
    {
        guard let conflict = self.conflicts.first else { return nil; }
        
        let number = self.buses.first { $0.id == conflict.busId; }?.number;
        let bus = number.map { "Bus \($0)"; } ?? "A bus";
        
        switch conflict.kind
        {
        case .busDoubleBooked:
            return "\(bus) is booked twice at overlapping times";
        case .driverDoubleBooked:
            return "\(bus)'s driver is booked twice at overlapping times";
        case .busInService:
            return "\(bus) is in service and cannot be assigned";
        case .busHasNoDriver:
            return "\(bus) has no default driver";
        }
    }
    
    /// Conflicts that must be fixed before publishing.
    var hasBlockingConflict: Bool
    {
        return self.conflicts.contains { .busHasNoDriver == $0.kind; };
    }
}

nonisolated struct ScheduleDay: Hashable, Sendable
{
    var schedule: DailySchedule;
    var items: [ScheduleItem];
    
    var isPublished: Bool { nil != self.schedule.publishedAt; }
}
