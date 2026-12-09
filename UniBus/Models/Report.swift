//
//  Reports.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//

import Foundation

// MARK: - Crowd reports (students)
nonisolated enum SeatLevel: String, Codable, CaseIterable, Hashable, Sendable
{
    case empty;
    case some;
    case almostFull;
    case full;
}

nonisolated enum ReportStatus: String, Codable, Hashable, Sendable
{
    case pending;
    case confirmed;
    case disputed;
    case expired;
}

nonisolated enum ReportPayload: Codable, Hashable, Sendable
{
    case seats(SeatLevel);
    case destination(Stop.ID); // "Where is this bus going?"
    case confirmDestination(agrees: Bool); // Heading to Campus? Yes / No, elsewhere
    case confirmRoute(Route.ID, agrees: Bool);
    
    /// Value of the `kind` column / `p_kind` argument.
    var kind: String
    {
        switch self
        {
        case .seats:
            return "seats";
        case .destination:
            return "destination";
        case .confirmDestination:
            return "confirmDestination";
        case .confirmRoute:
            return "confirmRoute";
        }
    }
}

nonisolated struct Report: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<Report>;
    
    let id: ID;
    let universityId: University.ID;
    let reporterId: User.ID;
    
    var busId: Bus.ID;
    var tripId: Trip.ID;
    var payload: ReportPayload;
    var reportedAtStopId: Stop.ID?;
    var createdAt: Date;
    var expiredAt: Date; // seats 30 min / destination 2h (OperatingRules)
    var status: ReportStatus;
    
    /// Flat database representation
    private enum CodingKeys: String, CodingKey
    {
        case id;
        case universityId;
        case reporterId;
        case busId;
        case tripId;
        
        case kind;
        case seatLevel;
        case stopId;
        case routeId;
        case agrees;
        
        case reportedAtStopId;
        case createdAt;
        case expiredAt;
        case status;
    }
    
    init(id: ID,
         universityId: University.ID,
         reporterId: User.ID,
         busId: Bus.ID,
         tripId: Trip.ID,
         payload: ReportPayload,
         reportedAtStopId: Stop.ID? = nil,
         createdAt: Date,
         expiredAt: Date,
         status: ReportStatus)
    {
        self.id = id
        self.universityId = universityId
        self.reporterId = reporterId
        self.busId = busId
        self.tripId = tripId
        self.payload = payload
        self.reportedAtStopId = reportedAtStopId
        self.createdAt = createdAt
        self.expiredAt = expiredAt
        self.status = status
    }
    
    init(from decoder: Decoder) throws
    {
        let c = try decoder.container(keyedBy: CodingKeys.self);
        self.id = try c.decode(ID.self, forKey: .id);
        self.universityId = try c.decode(University.ID.self, forKey: .universityId);
        self.reporterId = try c.decode(User.ID.self, forKey: .reporterId);
        self.busId = try c.decode(Bus.ID.self, forKey: .busId);
        self.tripId = try c.decode(Trip.ID.self, forKey: .tripId);
        self.reportedAtStopId = try c.decodeIfPresent(Stop.ID.self, forKey: .reportedAtStopId);
        self.createdAt = try c.decode(Date.self, forKey: .createdAt);
        self.expiredAt = try c.decode(Date.self, forKey: .expiredAt);
        self.status = try c.decode(ReportStatus.self, forKey: .status);
            
        let kind = try c.decode(String.self, forKey: .kind);
        switch kind
        {
        case "seats":
            self.payload = .seats(
                try c.decode(
                    SeatLevel.self,
                    forKey: .seatLevel
                )
            );
            
        case "destination":
            self.payload = .destination(
                try c.decode(
                    Stop.ID.self,
                    forKey: .stopId
                )
            );
            
        case "confirmDestination":
            self.payload = .confirmDestination(
                agrees: try c.decode(
                    Bool.self,
                    forKey: .agrees
                )
            );
            
        case "confirmRoute":
            self.payload = .confirmRoute(
                try c.decode(
                    Route.ID.self,
                    forKey: .routeId
                ),
                agrees: try c.decode(
                    Bool.self,
                    forKey: .agrees
                )
            );
            
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .kind,
                in: c,
                debugDescription: "Unknown report kind \(kind)"
            );
        }
    }
    
    func encode(to encoder: Encoder) throws
    {
        var c = encoder.container(keyedBy: CodingKeys.self);
        
        try c.encode(id, forKey: .id);
        try c.encode(universityId, forKey: .universityId);
        try c.encode(reporterId, forKey: .reporterId);
        try c.encode(busId, forKey: .busId);
        try c.encode(tripId, forKey: .tripId);
        try c.encodeIfPresent(reportedAtStopId, forKey: .reportedAtStopId);
        try c.encode(createdAt, forKey: .createdAt);
        try c.encode(expiredAt, forKey: .expiredAt);
        try c.encode(status, forKey: .status);
        try c.encode(payload.kind, forKey: .kind);
            
        switch payload
        {
        case .seats(let level):
            try c.encode(level, forKey: .seatLevel);
            
        case .destination(let stop):
            try c.encode(stop, forKey: .stopId);
            
        case .confirmDestination(let agrees):
            try c.encode(agrees, forKey: .agrees);
            
        case .confirmRoute(let route, let agrees):
            try c.encode(route, forKey: .routeId);
            try c.encode(agrees, forKey: .agrees);
        }
    }
}

// MARK: - Contribution
nonisolated enum Badge: String, Codable, CaseIterable, Hashable, Sendable
{
    case helper = "Helper";
    case regular = "Regular";
    case top10 = "Top 10";
}

nonisolated struct ContributionStats: Codable, Hashable, Sendable
{
    var reports: Int;
    var confirmations: Int;
    var points: Int;
    var badges: Set<Badge>;
}

nonisolated struct ContributionHistoryItem: Codable, Hashable, Sendable
{
    var reports: Report.ID;
    var title: String; // "Bus 24 -> Campus"
    var subtitle: String?; // Seats: "full"
    var date: Date;
    var status: ReportStatus;
}

nonisolated struct Contributions: Codable, Hashable, Sendable
{
    var stats: ContributionStats;
    var history: [ContributionHistoryItem];
}

// MARK: - Live location sharing (anonymous)
nonisolated struct LiveLocation: Codable, Hashable, Sendable
{
    var busId: Bus.ID;
    var tripId: Trip.ID;
    var point: GeoPoint;
    var speedKph: Double?;
    var headingDegrees: Double?;
    var updatedAt: Date;
    
    /// A position older than this is no longer shown as "live".
    static let freshness: TimeInterval = 90;
        
    var isUpdated: Bool
    {
        return Date().timeIntervalSince(self.updatedAt) < LiveLocation.freshness;
    }
}
