//
//  Reports.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//

import Foundation

// MARK: - Crowd reports (students)
enum SeatLevel: String, Codable, CaseIterable, Hashable
{
    case empty;
    case some;
    case almostFull;
    case full;
}

enum ReportStatus: String, Codable, Hashable
{
    case pending;
    case confirmed;
    case disputed;
    case expired;
}

enum ReportPayload: Codable, Hashable
{
    case seats(SeatLevel);
    case destination(Stop.ID); // "Where is this bus going?"
    case confirmDestination(agrees: Bool); // Heading to Campus? Yes / No, elsewhere
    case confirmRoute(Route.ID, agrees: Bool);
}

struct Report: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<Report>;
    
    let id: ID;
    let universityId: University.ID;
    let reporterId: User.ID;
    
    var busId: Bus.ID;
    var tripId: Trip.ID;
    var pyload: ReportPayload;
    var reportedAtStopId: Stop.ID?;
    var createdAt: Date;
    var expiredAt: Date; // seats 30 min / destination 2h (OperatingRules)
    var status: ReportStatus;
}

// MARK: - Contribution
enum Badge: String, Codable, CaseIterable, Hashable
{
    case helper = "Helper";
    case regular = "Regular";
    case top10 = "Top 10";
    
    
}

struct ContributionStats: Codable, Hashable
{
    var reports: Int;
    var confirmations: Int;
    var points: Int;
    var badges: Set<Badge>;
}

struct ContributionHistoryItem: Codable, Hashable
{
    var reports: Report.ID;
    var title: String; // "Bus 24 -> Campus"
    var subtitle: String?; // Seats: "full"
    var date: Date;
    var status: ReportStatus;
}

struct Contributions: Codable, Hashable
{
    var stats: ContributionStats;
    var history: [ContributionHistoryItem];
}

// MARK: - Live location sharing (anonymous)
struct LiveLocation: Codable, Hashable
{
    var busId: Bus.ID;
    var tripId: Trip.ID;
    var point: GeoPoint;
    var speedKph: Double?;
    var headingDegrees: Double?;
    var updatedAt: Date;
}
