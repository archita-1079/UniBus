//
//  User.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    // MARK: - Builders
    static let notificationsAll = NotificationPreferences(officialAlerts: true, departureReminders: true,
                                                          reminderLeadMinutes: 10, reportUpdates: true, sendAlerts: true)
    static let notificationsOfficialOnly = NotificationPreferences(officialAlerts: true, departureReminders: false,
                                                                   reminderLeadMinutes: 10, reportUpdates: false, sendAlerts: true)
    static let notificationsReminders20 = NotificationPreferences(officialAlerts: true, departureReminders: true,
                                                                  reminderLeadMinutes: 20, reportUpdates: false, sendAlerts: true)
    static let notificationsOff = NotificationPreferences(officialAlerts: false, departureReminders: false,
                                                          reminderLeadMinutes: 10, reportUpdates: false, sendAlerts: false)

    /// "Same every day": same times Mon–Fri, Sat/Sun off (or on, with `weekends: true`).
    static func commuteSame(_ morning: TimeOfDay, _ evening: TimeOfDay, weekends: Bool = false) -> CommuteSchedule {
        CommuteSchedule(isSameEveryDay: true, days: Weekday.allCases.map { (day) -> DayCommute in
            let off = !weekends && (day == .saturday || day == .sunday)
            return DayCommute(weekday: day, isEnabled: !off,
                              morning: off ? nil : morning, evening: off ? nil : evening)
        })
    }

    /// "Different each day": only the weekdays in `plan` are on.
    static func commutePerDay(_ plan: [Weekday: (TimeOfDay, TimeOfDay)]) -> CommuteSchedule {
        CommuteSchedule(isSameEveryDay: false, days: Weekday.allCases.map { (day) -> DayCommute in
            if let pair = plan[day] {
                return DayCommute(weekday: day, isEnabled: true, morning: pair.0, evening: pair.1)
            }
            return DayCommute(weekday: day, isEnabled: false, morning: nil, evening: nil)
        })
    }

    // MARK: - Managers
    private static func manager(_ n: Int, _ university: University.ID, _ name: String, _ email: String,
                                login: String, admin: Bool, mustChange: Bool,
                                createdBy: Int?, active: Bool = true, since: Date) -> User {
        User(id: userId(n), university: university, name: name, email: email,
             profile: .manager(ManagerProfile(lofinId: login, isAdmin: admin, mustChangePassword: mustChange,
                                              createdBy: createdBy.map { userId($0) })),
             createdAt: since, isActive: active)
    }

    static let managers: [User] = [
        manager(1, geuID, "Kartik Arora",  "kartikarora@geu.ac.in",  login: "mgr.geu.01", admin: true,  mustChange: false, createdBy: nil, since: MockClock.date(2026, 6, 1)),
        manager(2, geuID, "Meena Rawat",   "meena.rawat@geu.ac.in",  login: "mgr.geu.02", admin: true,  mustChange: false, createdBy: 1,   since: MockClock.date(2026, 6, 20)),
        manager(3, geuID, "Rakesh Verma",  "rakesh.verma@geu.ac.in", login: "mgr.geu.03", admin: false, mustChange: false, createdBy: 1,   since: MockClock.date(2026, 7, 14)),
        manager(4, geuID, "Suraj Negi",    "suraj.negi@geu.ac.in",   login: "mgr.geu.04", admin: false, mustChange: true,  createdBy: 2,   since: MockClock.date(2026, 11, 28)),   // never logged in
        manager(7, geuID, "Harsh Dobhal",  "harsh.dobhal@geu.ac.in", login: "mgr.geu.05", admin: false, mustChange: false, createdBy: 1,   active: false, since: MockClock.date(2026, 6, 25)),
        manager(5, ditID, "Ankit Saini",   "ankit.saini@dituniversity.edu.in", login: "mgr.dit.01", admin: true, mustChange: false, createdBy: nil, since: MockClock.date(2026, 8, 3)),
        manager(6, hzuID, "Pooja Negi",    "pooja.negi@hzu.ac.in",   login: "mgr.hzu.01", admin: true,  mustChange: true,  createdBy: nil, since: MockClock.date(2026, 9, 9))
    ]

    // MARK: - Students
    private struct StudentSeed {
        let university: University.ID
        let name: String
        let email: String
        let home: String?
        let commute: CommuteSchedule
        let notifications: NotificationPreferences
        let reporting: ReportingStatus
        let stats: ContributionStats
        var active: Bool = true
        var since: Date = MockClock.date(2026, 8, 20)
    }

    private static let studentSeeds: [(id: Int, seed: StudentSeed)] = [
        // 101 – the student from the screens (2301234@geu.ac.in), per-day timings, all alerts on
        (101, StudentSeed(university: geuID, name: "Aarav Sharma", email: "2301234@geu.ac.in", home: "Rajpur Road",
                          commute: commutePerDay([.monday: (t(8), t(18)), .tuesday: (t(11), t(16, 30)),
                                                  .wednesday: (t(8), t(16, 30)), .thursday: (t(8), t(18)),
                                                  .friday: (t(11), t(16, 30))]),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 14, confirmations: 32, points: 46, badges: [.helper, .regular]))),
        // 102 – power user, all badges
        (102, StudentSeed(university: geuID, name: "Ananya Rawat", email: "2301567@geu.ac.in", home: "Dharampur",
                          commute: commuteSame(t(7, 15), t(16, 30)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 52, confirmations: 140, points: 410, badges: [.helper, .regular, .top10]))),
        // 103 – warned (false reports), reminders only
        (103, StudentSeed(university: geuID, name: "Rohit Negi", email: "2302011@geu.ac.in", home: "ISBT",
                          commute: commutePerDay([.monday: (t(8), t(16, 30)), .wednesday: (t(11), t(18)), .friday: (t(8), t(16, 30))]),
                          notifications: notificationsReminders20, reporting: .warned,
                          stats: ContributionStats(reports: 9, confirmations: 3, points: 8, badges: []))),
        // 104 – second email domain (gehu.ac.in)
        (104, StudentSeed(university: geuID, name: "Simran Kaur", email: "2201890@gehu.ac.in", home: "Kargi",
                          commute: commuteSame(t(7, 45), t(18)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 6, confirmations: 11, points: 19, badges: [.helper]))),
        // 105 – blocked, 15 false reports
        (105, StudentSeed(university: geuID, name: "Devansh Joshi", email: "2400123@geu.ac.in", home: "Rispana",
                          commute: commuteSame(t(8), t(16, 30)),
                          notifications: notificationsAll, reporting: .blocked,
                          stats: ContributionStats(reports: 40, confirmations: 2, points: 5, badges: []))),
        // 106 – all notifications off
        (106, StudentSeed(university: geuID, name: "Priya Bisht", email: "2300456@geu.ac.in", home: "Railway Station",
                          commute: commuteSame(t(7, 30), t(16, 30)),
                          notifications: notificationsOff, reporting: .allowed,
                          stats: ContributionStats(reports: 21, confirmations: 40, points: 88, badges: [.helper, .regular]))),
        // 107 – Saturday classes too (weekends on)
        (107, StudentSeed(university: geuID, name: "Mohit Chauhan", email: "2301009@geu.ac.in", home: "Clock Tower",
                          commute: commuteSame(t(8), t(16, 30), weekends: true),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 17, confirmations: 25, points: 61, badges: [.helper, .regular]))),
        // 108 – official alerts only
        (108, StudentSeed(university: geuID, name: "Neha Panwar", email: "2200777@gehu.ac.in", home: "Doiwala",
                          commute: commuteSame(t(7), t(18)),
                          notifications: notificationsOfficialOnly, reporting: .allowed,
                          stats: ContributionStats(reports: 12, confirmations: 18, points: 40, badges: [.helper]))),
        // 109 – brand new student: no home stop yet, no contributions
        (109, StudentSeed(university: geuID, name: "Karan Thapa", email: "2302345@geu.ac.in", home: nil,
                          commute: commuteSame(t(8), t(16, 30)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 0, confirmations: 0, points: 0, badges: []),
                          since: MockClock.date(2026, 11, 30))),
        (110, StudentSeed(university: geuID, name: "Isha Gusain", email: "2301122@geu.ac.in", home: "Ballupur Chowk",
                          commute: commuteSame(t(7, 45), t(16, 30)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 8, confirmations: 15, points: 29, badges: [.helper]))),
        // 111 – warned
        (111, StudentSeed(university: geuID, name: "Yash Rana", email: "2400987@geu.ac.in", home: "Prem Nagar",
                          commute: commuteSame(t(8), t(18)),
                          notifications: notificationsAll, reporting: .warned,
                          stats: ContributionStats(reports: 10, confirmations: 4, points: 12, badges: []))),
        (112, StudentSeed(university: geuID, name: "Tanvi Bhatt", email: "2300888@geu.ac.in", home: "Majra",
                          commute: commutePerDay([.tuesday: (t(8), t(16, 30)), .thursday: (t(8), t(16, 30))]),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 25, confirmations: 60, points: 120, badges: [.helper, .regular]))),
        // 113 – deactivated account (left the university)
        (113, StudentSeed(university: geuID, name: "Arjun Kandari", email: "2301777@geu.ac.in", home: "Jakhan",
                          commute: commuteSame(t(8), t(16, 30)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 3, confirmations: 1, points: 4, badges: []),
                          active: false)),
        (114, StudentSeed(university: geuID, name: "Sneha Joshi", email: "2302099@geu.ac.in", home: "Rajpur Chowk",
                          commute: commuteSame(t(7, 15), t(18)),
                          notifications: notificationsReminders20, reporting: .allowed,
                          stats: ContributionStats(reports: 30, confirmations: 75, points: 160, badges: [.helper, .regular, .top10]))),
        (115, StudentSeed(university: geuID, name: "Vikas Rawat", email: "2400555@geu.ac.in", home: "Nepali Farm",
                          commute: commuteSame(t(8), t(16, 30)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 5, confirmations: 9, points: 14, badges: [.helper]))),
        (116, StudentSeed(university: geuID, name: "Riya Saini", email: "2301333@geu.ac.in", home: "Rajpur Road",
                          commute: commuteSame(t(7, 15), t(16, 30)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 19, confirmations: 33, points: 70, badges: [.helper, .regular]))),

        // DIT
        (201, StudentSeed(university: ditID, name: "Harsh Mittal", email: "2024001@dituniversity.edu.in", home: "Araghar",
                          commute: commuteSame(t(7, 45), t(17, 15)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 7, confirmations: 12, points: 25, badges: [.helper]))),
        (202, StudentSeed(university: ditID, name: "Kritika Arya", email: "2024002@dituniversity.edu.in", home: "Sahastradhara Crossing",
                          commute: commuteSame(t(9, 30), t(15)),
                          notifications: notificationsOfficialOnly, reporting: .allowed,
                          stats: ContributionStats(reports: 2, confirmations: 5, points: 8, badges: []))),
        (203, StudentSeed(university: ditID, name: "Nitin Bora", email: "2024003@dituniversity.edu.in", home: nil,
                          commute: commuteSame(t(7, 45), t(17, 15)),
                          notifications: notificationsAll, reporting: .warned,
                          stats: ContributionStats(reports: 6, confirmations: 1, points: 3, badges: []))),

        // HZU (inactive university)
        (301, StudentSeed(university: hzuID, name: "Lakshay Rawat", email: "2401001@hzu.ac.in", home: nil,
                          commute: commuteSame(t(8, 15), t(16)),
                          notifications: notificationsAll, reporting: .allowed,
                          stats: ContributionStats(reports: 0, confirmations: 0, points: 0, badges: []),
                          active: false))
    ]

    static let students: [User] = studentSeeds.map { (entry) -> User in
        let s = entry.seed
        let profile = StudentProfile(homeStopID: s.home.map { stopNamed($0).id },
                                     commute: s.commute,
                                     notifications: s.notifications,
                                     reporting: s.reporting,
                                     contributiions: s.stats)
        return User(id: userId(entry.id), university: s.university, name: s.name, email: s.email,
                    profile: .student(profile), createdAt: s.since, isActive: s.active)
    }

    static let users: [User] = managers + students

    static let userById: [User.ID: User] = Dictionary(uniqueKeysWithValues: users.map { ($0.id, $0) })

    // MARK: - Handy shortcuts for previews
    /// The student shown in the screens (2301234@geu.ac.in)
    static var sampleStudent: User { userById[userId(101)]! }
    /// The admin manager shown in the screens (Kartik Arora, mgr.geu.01)
    static var sampleManager: User { userById[userId(1)]! }
}
