//
//  User.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import Foundation

// MARK: - User
enum UserRole: String, Codable, Hashable
{
    case student;
    case manager;
}

enum Profile: Codable, Hashable
{
    case student(StudentProfile);
    case manager(ManagerProfile);
    
    var role: UserRole
    {
        switch self
        {
        case .student:
            return .student;
        case .manager:
            return .manager;
        }
    }
}

struct User: Identifiable, Codable, Hashable
{
    typealias ID = EntityID<User>
    
    let id: ID;
    let university: University.ID; // University id
    
    var name: String;
    var email: String;
    var profile: Profile;
    var createdAt: Date;
    var isActive: Bool;
    
    var role: UserRole
    {
        self.profile.role;
    }
}

// MARK: - Student
struct StudentProfile: Codable, Hashable
{
    var homeStopID: Stop.ID?;
    var commute: CommuteSchedule;
    var notifications: NotificationPreferences;
    var reporting: ReportingStatus;
    var contributiions: ContributionStats;
}

/// Schedule pick-up/ drop stop
struct CommuteSchedule: Codable, Hashable
{
    var isSameEveryDay: Bool; // "Same every day" vs "Different each day"
    var days: [DayCommute]; // Monday first, size will be 7 always
}

struct DayCommute: Codable, Hashable
{
    var weekday: Weekday;
    var isEnabled: Bool; // Sat/Sun "Off"
    var morning: TimeOfDay?; // Pick up time
    var evening: TimeOfDay?; // returning time
}

struct NotificationPreferences: Codable, Hashable
{
    var officialAlerts: Bool; // route or pickup changes
    var departureReminders: Bool;
    var reminderLeadMinutes: Int;
    var reportUpdates: Bool; // When other students confirm reports
    var sendAlerts: Bool; // master toggle on schedule screen
}

enum ReportingStatus: String, Codable, Hashable
{
    case allowed;
    case warned;
    case blocked;
}

// MARK: - Manager
struct ManagerProfile: Codable, Hashable
{
    var lofinId: String; // "mgr.geu.ac.in"
    var isAdmin: Bool; // Only admins create managers
    var mustChangePassword: Bool; // true after being created by an admin
    var createdBy: User.ID?;
}
