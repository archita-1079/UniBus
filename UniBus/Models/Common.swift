//
//  Common.swift
//  UniBus
//
//  Created by Super Charge 1 on 01/12/26.
//

import Foundation
import CoreLocation

// MARK: - Typed Identifiers
nonisolated struct EntityID<Entity>: Hashable, Codable, CustomStringConvertible
{
    let rawValue: UUID;
    var description: String { self.rawValue.uuidString; }
    
    init(_ rawValue: UUID = UUID())
    {
        self.rawValue = rawValue
    }
    init(from decoder: Decoder) throws
    {
        self.rawValue = try decoder.singleValueContainer().decode(UUID.self);
    }
    
    func encode(to encoder: Encoder) throws
    {
        var container = encoder.singleValueContainer();
        try container.encode(rawValue);
    }
}

// MARK: - Time of day ("08:30")
nonisolated struct TimeOfDay: Hashable, Comparable, Codable
{
    let hour: Int; // 0...23
    let minute: Int; // 0...59
    var minutesSinceMidnight: Int { self.hour * 60 + self.minute; }
    
    init(hour: Int, minute: Int = 0)
    {
        self.hour = hour;
        self.minute = minute;
    }
    
    static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool
    {
        return lhs.minutesSinceMidnight < rhs.minutesSinceMidnight;
    }
    
    // JSON: "HH:mm"
    init(from decoder: Decoder) throws
    {
        let text = try decoder.singleValueContainer().decode(String.self);
        let parts = text.split(separator: ":").compactMap { Int($0); }
        
        guard 2 == parts.count,
              (0...23).contains(parts[0]),
              (0...59).contains(parts[1]) else {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: decoder.codingPath,
                    debugDescription: "Expected HH:mm, got \(text)"
                )
            );
        }
        
        self.init(hour: parts[0], minute: parts[1]);
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer();
        try container.encode(String(format: "%02d:%02d", self.hour, self.minute));
    }
    
    func adding(minutes: Int) -> TimeOfDay
    {
        let total = ((self.minutesSinceMidnight + minutes) % 1440 + 1440) % 1440;
        return TimeOfDay(hour: total / 60, minute: total % 60);
    }
}

// MARK: - Calendar day ("2026-12-01")
nonisolated struct CalendarDay: Hashable, Comparable, Codable
{
    let year: Int;
    let month: Int;
    let day: Int;
    
    init(year: Int, month: Int, day: Int)
    {
        self.year = year;
        self.month = month;
        self.day = day;
    }
    
    init(_ date: Date = Date(), calender: Calendar = .current)
    {
        let c = calender.dateComponents([.year, .month, .day], from: date);
        self.init(year: c.year ?? 2000, month: c.month ?? 1, day: c.day ?? 1);
    }
    
    // JSON: "yyy-MM-dd"
    init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self);
        let parts = text.split(separator: "-").compactMap { Int($0); }
        
        guard 3 == parts.count else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: decoder.codingPath,
                    debugDescription: "Expected yyyy-MM-dd, got \(text)")
            );
        }
        
        self.init(year: parts[0], month: parts[1], day: parts[2]);
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer();
        
        try container.encode(String(format: "%04d-%02d-%02d", self.year, self.month, self.day));
    }
    
    static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool
    {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
    
    func weekday(calendar: Calendar = .current) -> Weekday
    {
        var parts = DateComponents();
        parts.year = year;
        parts.month = month;
        parts.day = day;
        
        let value = calendar
            .component(
                .weekday,
                from: calendar.date(from: parts) ?? Date()
            ) // 1 = Sunday
        
        return Weekday.allCases[(value + 5) % 7];
    }
}

nonisolated enum Weekday: String, Codable, CaseIterable, Hashable
{
    case monday;
    case tuesday;
    case wednesday;
    case thursday;
    case friday;
    case saturday;
    case sunday;
}

// MARK: - Geography
struct GeoPoint: Hashable, Codable
{
    var latitude: Double;
    var longitude: Double;
    
    var coordinate: CLLocationCoordinate2D
    {
        return CLLocationCoordinate2D(
            latitude: self.latitude,
            longitude: self.longitude
        )
    }
}

// MARK: - "Today only" vs "Update usual plan"
enum ApplyScope: String, Codable, Hashable
{
    case todayonly;
    case usualplan;
}
