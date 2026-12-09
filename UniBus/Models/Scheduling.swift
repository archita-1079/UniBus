//
//  Scheduling.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//

import Foundation

// MARK: - Usual plan
nonisolated struct Assignment: Identifiable, Codable, Hashable, Sendable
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

nonisolated enum ScheduleEntrySource: String, Codable, Hashable, Sendable
{
    case usualPlan; // badge "Usual plan"
    case changedToday; // badge "Changed today"
}

nonisolated struct ScheduleEntry: Identifiable, Codable, Hashable, Sendable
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
    var assignmentId: Assignment.ID?; // The usual-plan row this will be copied from updated usual plan 
}

nonisolated struct DailySchedule: Codable, Hashable, Sendable
{
    let universityId: University.ID;
    
    var day: CalendarDay;
    var entries: [ScheduleEntry];
    var publishedAt: Date?;
    var publishedBy: User.ID?;
    var hasUnpublishedChanges: Bool;
}

// MARK: - Conflicts
nonisolated enum ConflictKind: String, Codable, Hashable, Sendable
{
    case busDoubleBooked;
    case driverDoubleBooked;
    case busInService;
    case busHasNoDriver;
}

nonisolated struct ScheduleConflict: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<ScheduleConflict>;
    
    let id: ID;
    
    var kind: ConflictKind;
    var busId: Bus.ID;
    var departure: TimeOfDay;
    var entryIds: [ScheduleEntry.ID]; // The colliding entries
}
