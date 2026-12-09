//
//  University.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import Foundation

// MARK: - University
nonisolated struct University: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<University>;
    
    let id: ID;
    
    var name: String; // "Graphic Era University"
    var emailDomains: [String]; // ["geu.ac.in", "gehu.ac.in"]
    var operatingDays: Set<Weekday>; // Mon-Sat
    var departureTimes: [TimeOfDay]; // Campus departure timing 08:00, 11:00, ...
    var rules: OperatingRules;
    var isActive: Bool;
}

/// Operaing rules
nonisolated struct OperatingRules: Codable, Hashable, Sendable
{
    var seatReportExpiryMinutes: Int = 30;
    var destinationReportExpiryMinutes: Int = 120;
    var flagRouteMismatchAfterFalseReports: Int = 3;
    var autoExpireOutdatedReports: Bool = true;
}

// MARK: - Campus boarding spots
nonisolated struct PickupSpot: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<PickupSpot>;
    
    let id: ID;
    let universityId: University.ID;
    
    var name: String;
    var location: GeoPoint?;
    var isActive: Bool;
}
