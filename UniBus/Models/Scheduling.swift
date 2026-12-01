//
//  Scheduling.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//

import Foundation

// MARK: - Usual plan
struct Assignment: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<Assignment>;
    
    let id: ID;
    let universityId: University.ID;
    
    var routeId: Route.ID;
    var departure: TimeOfDay;
    var days: Set<Weekday>;
    var busIds: [Bus.ID] // several buses can share a departure
    var pickupSpotId: PickupSpot.ID;
    var isActive: Bool;
}

enum ScheduleEntrySource: String, Codable, Hashable
{
    case usualPlan; // badge "Usual plan"
    case changedToday; // badge "Changed today"
}

struct ScheduleEntry: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<ScheduleEntry>;
    
    let id: ID;
    let universityId: University.ID;
    
    var day: CalendarDay;
    var routeId: Route.ID;
    var departure: TimeOfDay;
    var busIds: [Bus.ID];
    var pickupSpotId: PickupSpot.ID;
    var source: ScheduleEntrySource;
}

struct DailySchedule: Codable, Hashable
{
    let universityId: University.ID;
    
    var day: CalendarDay;
    var entries: [ScheduleEntry];
    var publishedAt: Date?;
    var publishedBy: User.ID?;
    var hasUnpublishedChanges: Bool;
}

// MARK: - Conflicts
enum ConflictKind: String, Codable, Hashable
{
    case busDoubleBooked;
    case driverDoubleBooked;
    case busInService;
    case busHasNoDriver;
}

struct ScheduleConflict: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<ScheduleConflict>;
    
    let id: ID;
    
    var kind: ConflictKind;
    var busId: Bus.ID;
    var departure: TimeOfDay;
    var entryIds: [ScheduleEntry.ID]; // The colliding entries
}
