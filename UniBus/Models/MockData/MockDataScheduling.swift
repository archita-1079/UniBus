//
//  Scheduling.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    static let sixDays: Set<Weekday> = Set(Weekday.allCases.filter { $0 != .sunday })
    static let monToFri: Set<Weekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]

    // MARK: - Assignments (usual plan)
    private static let assignmentSeeds: [(route: String, time: TimeOfDay, days: Set<Weekday>, buses: [Int], spot: String, active: Bool)] = [
        // morning – towards campus
        ("R12", t(7),      monToFri, [11],      "Silver Jublee",   true),
        ("R4",  t(7),      sixDays,  [24],      "Gate 2",          true),
        ("R6",  t(7, 15),  sixDays,  [31, 27],  "Ground",          true),
        ("R4",  t(7, 30),  sixDays,  [18],      "Hill University", true),
        ("R8",  t(7, 30),  sixDays,  [29],      "Gate 2",          true),
        ("R9",  t(7, 45),  sixDays,  [14],      "Hill University", true),
        ("R11", t(7, 45),  sixDays,  [19],      "Deemed",          true),
        // morning – from campus
        ("R1",  t(8, 30),  sixDays,  [24, 18],  "Gate 2",          true),
        ("R7",  t(8, 30),  sixDays,  [31],      "Deemed",          true),
        ("R3",  t(8, 45),  sixDays,  [12],      "Hill University", true),
        ("R2",  t(8, 30),  sixDays,  [26],      "Gate 2",          false),   // route inactive -> assignment inactive
        // 11:00
        ("R10", t(11),     sixDays,  [12, 27],  "Ground",          true),
        ("R5",  t(11),     sixDays,  [14, 15],  "Gate 2",          true),
        ("R14", t(11),     sixDays,  [9],       "Silver Jublee",   true),
        ("R5",  t(11),     [.saturday], [25],   "Deemed",          true),    // Saturday only
        // 16:30
        ("R1",  t(16, 30), sixDays,  [24],      "Ground",          true),
        ("R5",  t(16, 30), sixDays,  [18, 31],  "Gate 2",          true),
        ("R3",  t(16, 30), sixDays,  [12],      "Hill University", true),
        // 18:00
        ("R5",  t(18),     sixDays,  [24, 29],  "Gate 2",          true),
        ("R10", t(18),     sixDays,  [27, 19],  "Ground",          true),
        ("R14", t(18),     monToFri, [9, 15],   "Silver Jublee",   true),
        ("R13", t(18),     sixDays,  [11],      "Gate 2",          false),   // inactive
        // DIT
        ("D1",  t(7, 45),  monToFri, [1],       "DIT Main Gate",   true),
        ("D2",  t(17, 15), monToFri, [2, 1],    "DIT Parking",     true)
    ]

    static let assignments: [Assignment] = assignmentSeeds.enumerated().map { (i, s) -> Assignment in
        let r = route(s.route)
        return Assignment(id: MockID.make(MockKind.assignment, i + 1),
                          universityId: r.universityId,
                          routeId: r.id,
                          departure: s.time,
                          days: s.days,
                          busIds: s.buses.map { bus($0).id },
                          pickupSpotId: pickupSpot(s.spot).id,
                          isActive: s.active)
    }

    // MARK: - Schedule entries (one real line on one date)
    private static func makeEntries(on day: CalendarDay, dayIndex: Int) -> [ScheduleEntry] {
        let weekday = day.weekday(calendar: MockClock.calendar)
        let applicable = assignments.filter { $0.isActive && $0.days.contains(weekday) }
        return applicable.enumerated().map { (i, a) -> ScheduleEntry in
            ScheduleEntry(id: MockID.make(MockKind.entry, dayIndex * 1000 + i + 1),
                          universityId: a.universityId, day: day, routeId: a.routeId,
                          departure: a.departure, busIds: a.busIds,
                          pickupSpotId: a.pickupSpotId, source: .usualPlan)
        }
    }

    private static func change(_ entries: inout [ScheduleEntry], route code: String, at time: TimeOfDay, buses numbers: [Int]) {
        let rid = route(code).id
        guard let i = entries.firstIndex(where: { $0.routeId == rid && $0.departure == time }) else { return }
        entries[i].busIds = numbers.map { bus($0).id }
        entries[i].source = .changedToday
    }

    private static func extra(_ entries: inout [ScheduleEntry], dayIndex: Int, number: Int, day: CalendarDay,
                              route code: String, at time: TimeOfDay, buses numbers: [Int], spot: String) {
        let r = route(code)
        entries.append(ScheduleEntry(id: MockID.make(MockKind.entry, dayIndex * 1000 + 900 + number),
                                     universityId: r.universityId, day: day, routeId: r.id,
                                     departure: time, busIds: numbers.map { bus($0).id },
                                     pickupSpotId: pickupSpot(spot).id, source: .changedToday))
    }

    private static func sorted(_ entries: [ScheduleEntry]) -> [ScheduleEntry] {
        entries.sorted { a, b in
            if a.departure != b.departure { return a.departure < b.departure }
            return (routeById[a.routeId]?.code ?? "") < (routeById[b.routeId]?.code ?? "")
        }
    }

    static let yesterdayEntries: [ScheduleEntry] = sorted(makeEntries(on: MockClock.yesterday, dayIndex: 1))

    /// Today has every kind of problem on purpose:
    ///  - bus 18 on R1 and R7 at 08:30              -> busDoubleBooked
    ///  - bus 29 (R8) and bus 33 (R11) share Manoj  -> driverDoubleBooked
    ///  - bus 28 is in service (R14 13:30)          -> busInService
    ///  - bus 35 has no driver (R5 15:00)           -> busHasNoDriver
    static let todayEntries: [ScheduleEntry] = {
        var entries = makeEntries(on: MockClock.today, dayIndex: 2)
        change(&entries, route: "R7", at: t(8, 30), buses: [18])
        change(&entries, route: "R3", at: t(8, 45), buses: [12])
        extra(&entries, dayIndex: 2, number: 1, day: MockClock.today, route: "R11", at: t(7, 30), buses: [33], spot: "Gate 2")
        extra(&entries, dayIndex: 2, number: 2, day: MockClock.today, route: "R14", at: t(13, 30), buses: [28], spot: "Silver Jublee")
        extra(&entries, dayIndex: 2, number: 3, day: MockClock.today, route: "R5", at: t(15), buses: [35], spot: "Ground")
        return sorted(entries)
    }()

    static let tomorrowEntries: [ScheduleEntry] = {
        var entries = makeEntries(on: MockClock.tomorrow, dayIndex: 3)
        change(&entries, route: "R10", at: t(11), buses: [21])
        return sorted(entries)
    }()

    static let scheduleEntries: [ScheduleEntry] = yesterdayEntries + todayEntries + tomorrowEntries

    static func entries(for university: University.ID, on day: CalendarDay) -> [ScheduleEntry] {
        scheduleEntries.filter { $0.universityId == university && $0.day == day }
    }

    // MARK: - Daily schedules (publish state)
    static let dailySchedules: [DailySchedule] = [
        DailySchedule(universityId: geuID, day: MockClock.yesterday,
                      entries: entries(for: geuID, on: MockClock.yesterday),
                      publishedAt: MockClock.date(MockClock.yesterday, t(6, 40)),
                      publishedBy: userId(2), hasUnpublishedChanges: false),
        // today: edited but NOT published yet -> "Publish today's schedule" is active
        DailySchedule(universityId: geuID, day: MockClock.today,
                      entries: entries(for: geuID, on: MockClock.today),
                      publishedAt: nil, publishedBy: nil, hasUnpublishedChanges: true),
        DailySchedule(universityId: geuID, day: MockClock.tomorrow,
                      entries: entries(for: geuID, on: MockClock.tomorrow),
                      publishedAt: MockClock.date(MockClock.today, t(7, 5)),
                      publishedBy: userId(3), hasUnpublishedChanges: true),     // published, then edited again
        DailySchedule(universityId: ditID, day: MockClock.today,
                      entries: entries(for: ditID, on: MockClock.today),
                      publishedAt: MockClock.date(MockClock.today, t(6, 30)),
                      publishedBy: userId(5), hasUnpublishedChanges: false)
    ]

    // MARK: - Conflicts (computed from the entries, same logic the backend would run)
    private struct FoundConflict {
        let kind: ConflictKind
        let bus: Bus.ID
        let time: TimeOfDay
        let entries: [ScheduleEntry.ID]
    }

    static func detectConflicts(in entries: [ScheduleEntry]) -> [ScheduleConflict] {
        struct Slot: Hashable { let key: String; let time: TimeOfDay }
        var found: [FoundConflict] = []

        // 1. same bus twice at the same departure time
        var byBus: [Slot: [ScheduleEntry.ID]] = [:]
        var busOfSlot: [Slot: Bus.ID] = [:]
        for e in entries {
            for b in e.busIds {
                let s = Slot(key: b.description, time: e.departure)
                byBus[s, default: []].append(e.id)
                busOfSlot[s] = b
            }
        }
        for (slot, ids) in byBus where ids.count > 1 {
            found.append(FoundConflict(kind: .busDoubleBooked, bus: busOfSlot[slot]!, time: slot.time, entries: ids))
        }

        // 2. same driver on two different buses at the same time
        var byDriver: [Slot: [(bus: Bus.ID, entry: ScheduleEntry.ID)]] = [:]
        for e in entries {
            for b in e.busIds {
                if let d = busById[b]?.defaultDriverId {
                    byDriver[Slot(key: d.description, time: e.departure), default: []].append((b, e.id))
                }
            }
        }
        for (slot, items) in byDriver where Set(items.map { $0.bus }).count > 1 {
            found.append(FoundConflict(kind: .driverDoubleBooked, bus: items[0].bus, time: slot.time, entries: items.map { $0.entry }))
        }

        // 3. bus in service / bus without driver
        for e in entries {
            for b in e.busIds {
                guard let bs = busById[b] else { continue }
                if bs.status == .service {
                    found.append(FoundConflict(kind: .busInService, bus: b, time: e.departure, entries: [e.id]))
                }
                if bs.defaultDriverId == nil {
                    found.append(FoundConflict(kind: .busHasNoDriver, bus: b, time: e.departure, entries: [e.id]))
                }
            }
        }

        let ordered = found.sorted { ($0.time, $0.kind.rawValue) < ($1.time, $1.kind.rawValue) }
        return ordered.enumerated().map { (i, c) -> ScheduleConflict in
            ScheduleConflict(id: MockID.make(MockKind.conflict, i + 1), kind: c.kind,
                             busId: c.bus, departure: c.time, entryIds: c.entries)
        }
    }

    /// Today's conflicts for Graphic Era (contains all four ConflictKind cases).
    static let scheduleConflicts: [ScheduleConflict] = detectConflicts(in: entries(for: geuID, on: MockClock.today))
    
    static func scheduleData(on day: CalendarDay = MockClock.today) -> [ScheduleData]
        {
            let entries = entries(for: geuID, on: day)
            let conflicts = detectConflicts(in: entries)

            return entries.map
            { entry -> ScheduleData in
                let route = routeById[entry.routeId]

                // bus chips
                let chips = entry.busIds.compactMap { busById[$0] }.map
                { bus -> BusChipData in
                    let driver = bus.defaultDriverId.flatMap { driverById[$0] }
                    let firstName = driver?.name.split(separator: " ").first.map(String.init)
                    let suffix = bus.status == .service ? "In service" : (firstName ?? "No driver")

                    return BusChipData(id: bus.id,
                                       title: "Bus \(String(format: "%02d", bus.number)) · \(suffix)",
                                       isWarning: bus.status == .service || driver == nil)
                }

                // red banners (only on the "changed today" entry when one is involved)
                let issues = conflicts
                    .filter { $0.entryIds.contains(entry.id) }
                    .filter
                    { conflict in
                        let changed = entries.filter { conflict.entryIds.contains($0.id) && $0.source == .changedToday }
                        return changed.isEmpty || changed.contains { $0.id == entry.id }
                    }
                    .map
                    { conflict -> String in
                        let number = String(format: "%02d", busById[conflict.busId]?.number ?? 0)
                        let time = conflict.departure.scheduleText

                        switch conflict.kind
                        {
                        case .busDoubleBooked:
                            let other = entries.first { conflict.entryIds.contains($0.id) && $0.id != entry.id }
                            let otherName = other.flatMap { routeById[$0.routeId]?.name } ?? "another route"
                            return "Bus \(number) is also on \(otherName) at \(time)"
                        case .driverDoubleBooked:
                            return "Driver of Bus \(number) is also on another bus at \(time)"
                        case .busInService:
                            return "Bus \(number) is in service and can’t be assigned"
                        case .busHasNoDriver:
                            return "Bus \(number) has no driver"
                        }
                    }

                return ScheduleData(id: entry.id,
                                    routeName: route?.name ?? "Unknown route",
                                    departureText: entry.departure.scheduleText,
                                    source: entry.source,
                                    buses: chips,
                                    issues: issues)
            }
        }
}

extension TimeOfDay
{
    /// 08:30 -> "8:30 AM", 16:30 -> "4:30 PM"
    var scheduleText: String
    {
        let hour12 = hour % 12 == 0 ? 12 : hour % 12
        return String(format: "%d:%02d %@", hour12, minute, hour < 12 ? "AM" : "PM")
    }
}
