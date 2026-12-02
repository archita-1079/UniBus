//
//  Trip.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    // MARK: - Trips
    private static func tripPhase(day: CalendarDay, departure: Date, delay: TimeInterval,
                                  travel: TimeInterval, outOfService: Bool) -> TripPhase {
        if outOfService { return .cancelled }
        if day < MockClock.today { return .completed }
        if day > MockClock.today { return .schedules }
        let now = MockClock.now
        if now >= departure + delay + travel { return .completed }
        if now >= departure + delay { return .onTheWay }
        if departure.timeIntervalSince(now) <= 30 * 60 { return .boarding }
        return .schedules
    }

    private static func makeTrips(from entries: [ScheduleEntry], startingAt start: Int) -> [Trip] {
        var result: [Trip] = []
        var n = start
        let now = MockClock.now

        for entry in entries {
            guard let rt = routeById[entry.routeId] else { continue }
            for busId in entry.busIds {
                guard let bs = busById[busId] else { continue }
                n += 1

                let departure = MockClock.date(entry.day, entry.departure)
                let travel = TimeInterval(rt.travelTimeMinutes * 60)
                let delay = TimeInterval(((n * 7) % 9) * 60)
                let ph = tripPhase(day: entry.day, departure: departure, delay: delay,
                                   travel: travel, outOfService: bs.status == .service)

                var seat: SeatLevel? = nil
                var seatAt: Date? = nil
                var reportCount = 0
                switch ph {
                case .schedules, .cancelled:
                    break
                case .boarding:
                    seat = SeatLevel.allCases[n % 4]
                    seatAt = now.addingTimeInterval(-180)
                    reportCount = n % 4 + 1
                case .onTheWay, .completed:
                    seat = SeatLevel.allCases[(n + 1) % 4]
                    seatAt = min(now, departure.addingTimeInterval(delay + 600))
                    reportCount = n % 7 + 2
                }

                let started = (ph == .onTheWay || ph == .completed)
                result.append(Trip(
                    id: MockID.make(MockKind.trip, n),
                    universityId: entry.universityId,
                    day: entry.day,
                    scheduleEntryId: entry.id,
                    busId: busId,
                    routeId: rt.id,
                    driverId: bs.defaultDriverId,
                    direction: rt.direction,
                    pickupSpotId: entry.pickupSpotId,
                    source: .official,
                    scheduledDeparture: departure,
                    actualDeparture: started ? departure.addingTimeInterval(delay) : nil,
                    actualArrival: ph == .completed
                        ? departure.addingTimeInterval(delay + travel + TimeInterval((n % 5) * 60)) : nil,
                    phase: ph,
                    seatLevel: seat,
                    seatLevelUpdatedAt: seatAt,
                    reportCount: reportCount))
            }
        }
        return result
    }

    /// Trips nobody assigned – they exist only because students reported them.
    static let crowdReportedTrips: [Trip] = [
        // Bus 07: no official assignment, route still unknown (students disagree: Doiwala 4 / Railway Station 3)
        Trip(id: MockID.make(MockKind.trip, 9001), universityId: geuID, day: MockClock.today,
             scheduleEntryId: nil, busId: bus(7).id, routeId: nil, driverId: nil, direction: nil,
             pickupSpotId: nil, source: .crowdReported,
             scheduledDeparture: MockClock.date(MockClock.today, t(7, 50)),
             actualDeparture: MockClock.date(MockClock.today, t(7, 52)),
             actualArrival: nil, phase: .onTheWay,
             seatLevel: .some, seatLevelUpdatedAt: MockClock.now.addingTimeInterval(-240), reportCount: 7),
        // Bus 22: crowd-reported but route already matched from student reports
        Trip(id: MockID.make(MockKind.trip, 9002), universityId: geuID, day: MockClock.today,
             scheduleEntryId: nil, busId: bus(22).id, routeId: route("R12").id, driverId: nil, direction: .toCampus,
             pickupSpotId: nil, source: .crowdReported,
             scheduledDeparture: MockClock.date(MockClock.today, t(8, 10)),
             actualDeparture: nil, actualArrival: nil, phase: .boarding,
             seatLevel: nil, seatLevelUpdatedAt: nil, reportCount: 3),
        // yesterday, finished, route never identified
        Trip(id: MockID.make(MockKind.trip, 9003), universityId: geuID, day: MockClock.yesterday,
             scheduleEntryId: nil, busId: bus(22).id, routeId: nil, driverId: nil, direction: nil,
             pickupSpotId: nil, source: .crowdReported,
             scheduledDeparture: MockClock.date(MockClock.yesterday, t(17, 40)),
             actualDeparture: MockClock.date(MockClock.yesterday, t(17, 44)),
             actualArrival: MockClock.date(MockClock.yesterday, t(18, 31)), phase: .completed,
             seatLevel: .almostFull, seatLevelUpdatedAt: MockClock.date(MockClock.yesterday, t(17, 55)), reportCount: 5)
    ]

    /// ~100 trips: yesterday (all completed / cancelled), today (every phase), tomorrow (scheduled).
    static let trips: [Trip] =
        makeTrips(from: yesterdayEntries, startingAt: 1000)
        + makeTrips(from: todayEntries, startingAt: 2000)
        + makeTrips(from: tomorrowEntries, startingAt: 3000)
        + crowdReportedTrips

    static let todayTrips: [Trip] = trips.filter { $0.day == MockClock.today }
    static let yesterdayTrips: [Trip] = trips.filter { $0.day == MockClock.yesterday }
    static let tripById: [Trip.ID: Trip] = Dictionary(uniqueKeysWithValues: trips.map { ($0.id, $0) })

    // MARK: - Live locations (only for trips that are on the way right now)
    private static func position(on route: Route, elapsedMinutes: Double) -> (point: GeoPoint, heading: Double)? {
        let pts: [(offset: Double, point: GeoPoint)] = route.stops.compactMap { rs in
            guard let p = stopById[rs.stopId]?.location else { return nil }
            return (Double(rs.offsetMinutes), p)
        }
        guard pts.count >= 2 else { return nil }
        let clamped = min(max(elapsedMinutes, pts.first!.offset), pts.last!.offset)
        for i in 0..<(pts.count - 1) {
            let a = pts[i], b = pts[i + 1]
            if clamped <= b.offset {
                let span = max(b.offset - a.offset, 0.001)
                let f = (clamped - a.offset) / span
                let lat = a.point.latitude + (b.point.latitude - a.point.latitude) * f
                let lon = a.point.longitude + (b.point.longitude - a.point.longitude) * f
                let degrees = atan2(b.point.longitude - a.point.longitude, b.point.latitude - a.point.latitude) * 180 / .pi
                let heading = (degrees + 360).truncatingRemainder(dividingBy: 360)
                return (GeoPoint(latitude: lat, longitude: lon), heading)
            }
        }
        return nil
    }

    static let liveLocations: [LiveLocation] = {
        var list: [LiveLocation] = []
        let now = MockClock.now
        for (i, trip) in todayTrips.enumerated() where trip.phase == .onTheWay {
            // student-shared location for the crowd-reported bus (54 km/h, like the screen)
            guard let routeId = trip.routeId, let rt = routeById[routeId], let started = trip.actualDeparture else {
                list.append(LiveLocation(busId: trip.busId, tripId: trip.id,
                                         point: GeoPoint(latitude: 30.2895, longitude: 78.0012),
                                         speedKph: 54, headingDegrees: 38,
                                         updatedAt: now.addingTimeInterval(-8)))
                continue
            }
            let elapsed = now.timeIntervalSince(started) / 60
            guard let pos = position(on: rt, elapsedMinutes: elapsed) else { continue }
            let cruise = (rt.distanceKm ?? 12) / Double(max(rt.travelTimeMinutes, 1)) * 60
            let speed = (cruise * (0.8 + Double(i % 5) * 0.1)).rounded()
            list.append(LiveLocation(busId: trip.busId, tripId: trip.id, point: pos.point,
                                     speedKph: speed,
                                     headingDegrees: pos.heading.rounded(),
                                     updatedAt: now.addingTimeInterval(-Double((i % 4) * 10 + 3))))
        }
        // one with unknown speed / heading to test optionals
        if let first = list.first {
            list.append(LiveLocation(busId: bus(9).id, tripId: first.tripId,
                                     point: GeoPoint(latitude: 30.3100, longitude: 78.0300),
                                     speedKph: nil, headingDegrees: nil,
                                     updatedAt: now.addingTimeInterval(-95)))
        }
        return list
    }()

    // MARK: - BusLiveState for every bus (fleet list row)
    static let busLiveStates: [Bus.ID: BusLiveState] = {
        var map: [Bus.ID: BusLiveState] = [:]
        for bs in buses {
            if bs.status == .service { map[bs.id] = .inService; continue }
            let mine = todayTrips.filter { $0.busId == bs.id && $0.phase != .cancelled }
            if mine.contains(where: { $0.phase == .onTheWay }) {
                map[bs.id] = .onTheWay
            } else if let next = mine.filter({ $0.phase == .boarding || $0.phase == .schedules })
                                     .min(by: { $0.scheduledDeparture < $1.scheduledDeparture }) {
                map[bs.id] = .departs(MockClock.timeOfDay(next.scheduledDeparture))
            } else {
                map[bs.id] = .idle
            }
        }
        return map
    }()
}
