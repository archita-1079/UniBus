//
//  BusReport.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
import Foundation

/// How full the bus is the "Capacity"  on Add bus info.
enum Capacity: CaseIterable
{
    case empty;
    case some;
    case almostFull;
    case full;

    var label: String
    {
        switch(self)
        {
        case .empty:
            return "Empty";
        case .some:
            return "Some";
        case .almostFull:
            return "Almost full";
        case .full:
            return "Full";
        }
    }
}

/// When the bus leaves 
enum LeavesIn: CaseIterable
{
    case now;
    case fiveMin;
    case tenMin;
    case fifteenPlus;

    var label: String
    {
        switch(self)
        {
        case .now:
            return "Now";
        case .fiveMin:
            return "5 min";
        case .tenMin:
            return "10 min";
        case .fifteenPlus:
            return "15+ min";
        }
    }
}

/// What a student sends from the "Add bus info" screen.
struct BusReport: Identifiable
{
    let id = UUID();
    let fleetId: UUID;
    let destination: String;
    let capacity: Capacity;
    let leavesIn: LeavesIn;
    let reportedAt: Date;
}

/// Live status of a bus on the student home screen.
enum LiveTripStatus
{
    case onTheWay;
    case boarding;
    case expired;

    var label: String
    {
        switch(self)
        {
        case .onTheWay:
            return "On the way";
        case .boarding:
            return "Boarding";
        case .expired:
            return "Journey expired";
        }
    }

    var tagType: TagType
    {
        switch(self)
        {
        case .onTheWay:
            return .secondary;
        case .boarding:
            return .accent;
        case .expired:
            return .secondary;
        }
    }
}
// data shown on the "thanks! , sent" screen after
struct ReportSummary: Identifiable, Hashable
{
    let id = UUID();
    let busNumber: String;
    let destination: String;
    let routeText: String;
    let agreeCount: Int;
    let waitingStop: String?;
}
/// "4:20 PM" style time, used on the bus screens.
func shortTime(_ date: Date) -> String
{
    let formatter = DateFormatter();
    formatter.calendar = MockClock.calendar;
    formatter.timeZone = MockClock.calendar.timeZone;
    formatter.dateFormat = "h:mm a";
    return formatter.string(from: date);
}

