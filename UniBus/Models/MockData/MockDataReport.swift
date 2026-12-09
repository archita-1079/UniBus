//
//  Report.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    // MARK: - Reports
    private static func rules(for university: University.ID) -> OperatingRules {
        universities.first { $0.id == university }?.rules ?? OperatingRules()
    }

    /// ~170 reports. Covers all four payload kinds and all four statuses.
    ///  - normal students report seats / destination / confirm-destination / confirm-route on every live or finished trip
    ///  - student 105 (blocked) has 15 disputed reports, 111 has 4, 103 has 3 (the "flagged students")
    ///  - Bus 07 has 4 votes for Doiwala and 3 for Railway Station (the "Where is Bus 07 going?" screen)
    static let reports: [Report] = {
        var list: [Report] = []
        var counter = 0
        let now = MockClock.now

        func add(reporter: Int, trip: Trip, payload: ReportPayload, stop: Stop.ID?,
                 created: Date, forced: ReportStatus? = nil) {
            counter += 1
            var createdAt = created
            if trip.day == MockClock.today {
                // never create reports in the future
                createdAt = min(created, now.addingTimeInterval(-20 * Double(counter % 9 + 1)))
            }
            let r = rules(for: trip.universityId)
            let minutes: Int
            if case .seats = payload { minutes = r.seatReportExpiryMinutes } else { minutes = r.destinationReportExpiryMinutes }
            let expires = createdAt.addingTimeInterval(Double(minutes) * 60)

            let status: ReportStatus
            if let f = forced { status = f }
            else if expires <= now { status = .expired }
            else if counter % 3 == 0 { status = .pending }
            else { status = .confirmed }

            list.append(Report(id: MockID.make(MockKind.report, counter),
                               universityId: trip.universityId,
                               reporterId: userId(reporter),
                               busId: trip.busId,
                               tripId: trip.id,
                               payload: payload,
                               reportedAtStopId: stop,
                               createdAt: createdAt,
                               expiredAt: expires,
                               status: status))
        }

        func start(of trip: Trip) -> Date {
            trip.actualDeparture ?? trip.scheduledDeparture.addingTimeInterval(-15 * 60)
        }

        // --- everyday reports -------------------------------------------------------------
        let reporters = [101, 102, 104, 106, 107, 108, 109, 110, 112, 114, 115, 116]   // allowed + active students
        let liveTrips = trips.filter {
            $0.universityId == geuID && $0.source == .official &&
            ($0.phase == .boarding || $0.phase == .onTheWay || $0.phase == .completed)
        }

        for (i, trip) in liveTrips.enumerated() {
            guard let routeId = trip.routeId, let rt = routeById[routeId],
                  let destination = rt.destinationStopId else { continue }
            let t0 = start(of: trip)
            let atStop = rt.stops[i % rt.stops.count].stopId

            add(reporter: reporters[i % reporters.count], trip: trip,
                payload: .seats(SeatLevel.allCases[(i + 1) % 4]), stop: atStop,
                created: t0.addingTimeInterval(Double(i % 15 + 2) * 60))

            if i % 2 == 0 {
                add(reporter: reporters[(i + 3) % reporters.count], trip: trip,
                    payload: .destination(destination), stop: atStop,
                    created: t0.addingTimeInterval(Double(i % 9 + 4) * 60))
            }
            if i % 3 == 0 {
                let agrees = (i % 5 != 0)
                add(reporter: reporters[(i + 5) % reporters.count], trip: trip,
                    payload: .confirmDestination(agrees: agrees), stop: atStop,
                    created: t0.addingTimeInterval(Double(i % 11 + 6) * 60),
                    forced: agrees ? nil : .disputed)
            }
            if i % 4 == 0 {
                let agrees = (i % 7 != 0)
                add(reporter: reporters[(i + 7) % reporters.count], trip: trip,
                    payload: .confirmRoute(rt.id, agrees: agrees), stop: atStop,
                    created: t0.addingTimeInterval(Double(i % 13 + 3) * 60),
                    forced: agrees ? nil : .disputed)
            }
        }

        // --- flagged students -------------------------------------------------------------
        let wrongStops = [stopNamed("Doiwala"), stopNamed("Nepali Farm")]
        for (i, trip) in liveTrips.prefix(15).enumerated() {                    // 105 blocked · 15 false reports
            add(reporter: 105, trip: trip, payload: .destination(wrongStops[i % 2].id), stop: nil,
                created: start(of: trip).addingTimeInterval(Double(i % 6 + 1) * 60), forced: .disputed)
        }
        for i in [3, 6, 9, 12] where i < liveTrips.count {                      // 111 warned · 4 false reports
            let trip = liveTrips[i]
            if let rid = trip.routeId {
                add(reporter: 111, trip: trip, payload: .confirmRoute(rid, agrees: false), stop: nil,
                    created: start(of: trip).addingTimeInterval(240), forced: .disputed)
            }
        }
        for i in [2, 5, 8] where i < liveTrips.count {                          // 103 warned · 3 false reports
            let trip = liveTrips[i]
            add(reporter: 103, trip: trip, payload: .destination(wrongStops[0].id), stop: nil,
                created: start(of: trip).addingTimeInterval(180), forced: .disputed)
        }

        // --- Bus 07: no official assignment, students disagree ----------------------------
        if let bus07 = crowdReportedTrips.first(where: { $0.busId == bus(7).id && $0.day == MockClock.today }) {
            let t0 = MockClock.date(MockClock.today, t(7, 53))
            for (k, reporter) in [101, 102, 104, 106].enumerated() {            // Doiwala · 4
                add(reporter: reporter, trip: bus07, payload: .destination(stopNamed("Doiwala").id),
                    stop: stopNamed("ISBT").id, created: t0.addingTimeInterval(Double(k) * 90))
            }
            for (k, reporter) in [107, 108, 109].enumerated() {                 // Railway Station · 3
                add(reporter: reporter, trip: bus07, payload: .destination(stopNamed("Railway Station").id),
                    stop: stopNamed("Clock Tower").id, created: t0.addingTimeInterval(Double(k) * 100 + 30))
            }
            add(reporter: 110, trip: bus07, payload: .seats(.some), stop: stopNamed("ISBT").id,
                created: t0.addingTimeInterval(500))
        }

        // --- Bus 22: crowd-reported, route matched to R12 ---------------------------------
        if let bus22 = crowdReportedTrips.first(where: { $0.busId == bus(22).id && $0.day == MockClock.today }) {
            let t0 = MockClock.date(MockClock.today, t(7, 58))
            for (k, reporter) in [108, 112, 114].enumerated() {
                add(reporter: reporter, trip: bus22, payload: .destination(stopNamed("Campus").id),
                    stop: stopNamed("Doiwala").id, created: t0.addingTimeInterval(Double(k) * 60))
            }
            add(reporter: 116, trip: bus22, payload: .confirmRoute(route("R12").id, agrees: true),
                stop: stopNamed("Selaqui").id, created: t0.addingTimeInterval(240))
        }

        // --- DIT ---------------------------------------------------------------------------
        let ditTrips = trips.filter {
            $0.universityId == ditID && $0.source == .official &&
            ($0.phase == .onTheWay || $0.phase == .completed)
        }
        for (i, trip) in ditTrips.prefix(4).enumerated() {
            add(reporter: 201 + (i % 2), trip: trip, payload: .seats(SeatLevel.allCases[i % 4]), stop: nil,
                created: start(of: trip).addingTimeInterval(300))
        }

        return list.sorted { $0.createdAt > $1.createdAt }          // newest first
    }()

    static func reports(by reporter: User.ID) -> [Report] {
        reports.filter { $0.reporterId == reporter }
    }

    // MARK: - Contribution history / Contributions
    private static func seatLabel(_ level: SeatLevel) -> String {
        switch level {
        case .empty:      return "empty"
        case .some:       return "some"
        case .almostFull: return "almost full"
        case .full:       return "full"
        }
    }

    static func historyItem(for report: Report) -> ContributionHistoryItem {
        let number = busById[report.busId]?.number ?? 0
        var destination = "Unknown"

        if case .destination(let stopId) = report.payload, let named = stopById[stopId] {
            destination = named.name
        } else if let routeId = tripById[report.tripId]?.routeId,
                  let rt = routeById[routeId],
                  let last = rt.destinationStopId,
                  let named = stopById[last] {
            destination = named.name
        }

        let subtitle: String
        switch report.payload {
        case .seats(let level):                 subtitle = "Seats: \(seatLabel(level))"
        case .destination:                      subtitle = "Destination"
        case .confirmDestination(let agrees):   subtitle = agrees ? "Confirmed destination" : "Said bus goes elsewhere"
        case .confirmRoute(_, let agrees):      subtitle = agrees ? "Confirmed route" : "Disagreed with route"
        }

        return ContributionHistoryItem(reports: report.id,
                                       title: "Bus \(String(format: "%02d", number)) → \(destination)",
                                       subtitle: subtitle,
                                       date: report.createdAt,
                                       status: report.status)
    }

    /// stats come from the student's profile, history from their latest 8 reports.
    static let contributions: [User.ID: Contributions] = {
        var map: [User.ID: Contributions] = [:]
        for user in students {
            guard case .student(let profile) = user.profile else { continue }
            let history = reports(by: user.id).prefix(8).map { historyItem(for: $0) }
            map[user.id] = Contributions(stats: profile.contributiions, history: Array(history))
        }
        return map
    }()

    /// The screen's student (14 reports · 32 confirmations · 46 points)
    static var sampleContributions: Contributions { contributions[userId(101)]! }
}
