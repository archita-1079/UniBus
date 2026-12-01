//
//  Route.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import Foundation

// MARK: - Stop
enum StopKind: String, Codable, Hashable
{
    case campus;
    case stop;
}

struct Stop: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<Stop>;
    
    let id: ID;
    let universityId: University.ID;
    
    var name: String; // "Kargi"
    var detail: String? // "Kargi chowk", "graphic Era University • Main Gate"
    var kind: StopKind;
    var location: GeoPoint?;
}

// MARK: - Route
enum RouteStatus: String, Codable, Hashable
{
    case active;
    case inactive;
}

struct RouteStop: Codable, Hashable
{
    var stopId: Stop.ID;
    var sequence: Int; // 1-based
    var offsetMinutes: Int; // from the route start; 0, 12, 25,...
}

struct Route: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<Route>;
    
    let id: ID;
    let universityId: University.ID;
    
    var code: String; // "R7"
    var name: String;
    var direction: TripDirection; // toCampus / fromCampus
    var stops: [RouteStop]
    var status: RouteStatus;
    var distanceKm: Double?;
    var polyline: [GeoPoint]?; // For creating map
    var originStopId: Stop.ID? { self.stops.first?.stopId; }
    var destinationStopId: Stop.ID? { self.stops.last?.stopId; }
    var stopCount: Int { self.stops.count; }
    var travelTimeMinutes: Int { self.stops.last?.offsetMinutes ?? 0; }
    
    /// Arriuval time at every stop for a departure
    func timetable(departing time: TimeOfDay) -> [(stopid: Stop.ID, time: TimeOfDay)] {
        self.stops.map{ ($0.stopId, time.adding(minutes: $0.offsetMinutes)); }
    }
}

enum TripDirection: String, Codable, CaseIterable, Hashable
{
    case toCampus;
    case fromCampus;
}
