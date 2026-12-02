//
//  Routes.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    // MARK: - Stops
    private static let geuStopSeeds: [(name: String, detail: String?, kind: StopKind, lat: Double, lon: Double)] = [
        // campus stops
        ("Campus",          "Graphic Era University · Main Gate", .campus, 30.2699, 77.9930),
        ("Gate 2",          "Campus · Gate 2",                    .campus, 30.2686, 77.9955),
        ("Parking",         "Campus parking",                     .campus, 30.2705, 77.9922),
        ("Hostel",          "Hostel block",                       .campus, 30.2672, 77.9941),
        // city stops
        ("Dharampur",       "Dharampur Chowk",                    .stop,   30.3042, 78.0215),
        ("Rispana",         "Rispana Pul",                        .stop,   30.3016, 78.0509),
        ("Rispana Bridge",  nil,                                  .stop,   30.3095, 78.0420),
        ("ISBT",            "ISBT Dehradun",                      .stop,   30.2880, 77.9990),
        ("Rajpur Road",     "Rajpur Road · main stop",            .stop,   30.3398, 78.0580),
        ("Rajpur Chowk",    "Rajpur Chowk",                       .stop,   30.3510, 78.0610),
        ("Clock Tower",     "City centre",                        .stop,   30.3243, 78.0414),
        ("Railway Station", "Dehradun Railway Station",           .stop,   30.3157, 78.0322),
        ("Kargi",           "Kargi Chowk",                        .stop,   30.2968, 78.0110),
        ("Nepali Farm",     nil,                                  .stop,   30.2860, 78.0320),
        ("Doiwala",         "Doiwala Chowk",                      .stop,   30.1860, 78.1190),
        ("Ballupur Chowk",  nil,                                  .stop,   30.3250, 78.0120),
        ("Prem Nagar",      "Prem Nagar Market",                  .stop,   30.3000, 77.9780),
        ("Majra",           "Majra Chowk",                        .stop,   30.3130, 78.0000),
        ("Jakhan",          nil,                                  .stop,   30.3240, 78.0580),
        ("Selaqui",         "Selaqui Industrial Area",            .stop,   0,       0)        // location set to nil below
    ]

    private static let ditStopSeeds: [(name: String, detail: String?, kind: StopKind, lat: Double, lon: Double)] = [
        ("DIT Campus",           "DIT University · Main Gate", .campus, 30.3958, 78.0728),
        ("Mussoorie Diversion",  "Mussoorie Diversion Road",   .stop,   30.3720, 78.0690),
        ("Sahastradhara Crossing", nil,                        .stop,   30.3880, 78.0980),
        ("Araghar",              "Araghar Chowk",              .stop,   30.3180, 78.0360)
    ]

    static let stops: [Stop] = {
        let geu = geuStopSeeds.enumerated().map { (i, s) -> Stop in
            Stop(id: MockID.make(MockKind.stop, i + 1), universityId: geuID,
                 name: s.name, detail: s.detail, kind: s.kind,
                 location: s.name == "Selaqui" ? nil : GeoPoint(latitude: s.lat, longitude: s.lon))
        }
        let dit = ditStopSeeds.enumerated().map { (i, s) -> Stop in
            Stop(id: MockID.make(MockKind.stop, 101 + i), universityId: ditID,
                 name: s.name, detail: s.detail, kind: s.kind,
                 location: GeoPoint(latitude: s.lat, longitude: s.lon))
        }
        return geu + dit
    }()

    static let stopById: [Stop.ID: Stop] = Dictionary(uniqueKeysWithValues: stops.map { ($0.id, $0) })

    static func stopNamed(_ name: String) -> Stop {
        stops.first { $0.name == name }!
    }

    // MARK: - Routes
    private static func makeRoute(_ n: Int, _ code: String, _ name: String,
                                  _ direction: TripDirection, _ status: RouteStatus,
                                  km: Double?, withPolyline: Bool = true,
                                  university: University.ID = geuID,
                                  path: [(String, Int)]) -> Route {
        let routeStops = path.enumerated().map { (i, p) -> RouteStop in
            RouteStop(stopId: stopNamed(p.0).id, sequence: i + 1, offsetMinutes: p.1)
        }
        let points = routeStops.compactMap { stopById[$0.stopId]?.location }
        return Route(id: MockID.make(MockKind.route, n), universityId: university,
                     code: code, name: name, direction: direction,
                     stops: routeStops, status: status, distanceKm: km,
                     polyline: (withPolyline && points.count >= 2) ? points : nil)
    }

    /// 14 Graphic Era routes (both directions, active + inactive, with/without distance & polyline) + 2 DIT routes.
    static let routes: [Route] = [
        makeRoute(1, "R1", "Gate 2 → Dharampur", .fromCampus, .active, km: 14.2, path: [
            ("Gate 2", 0), ("Majra", 4), ("Ballupur Chowk", 7), ("Clock Tower", 10),
            ("Rajpur Road", 20), ("ISBT", 30), ("Rispana", 35), ("Dharampur", 40)]),
        makeRoute(2, "R2", "Parking → Nepali Farm", .fromCampus, .inactive, km: 11.5, path: [
            ("Parking", 0), ("Prem Nagar", 5), ("Majra", 10), ("Ballupur Chowk", 16),
            ("ISBT", 22), ("Railway Station", 28), ("Nepali Farm", 34)]),
        makeRoute(3, "R3", "Hostel → Station", .fromCampus, .active, km: 12.8, path: [
            ("Hostel", 0), ("Gate 2", 3), ("Prem Nagar", 8), ("Majra", 13),
            ("ISBT", 20), ("Clock Tower", 28), ("Railway Station", 35)]),
        makeRoute(4, "R4", "Dharampur → Campus", .toCampus, .active, km: 16.0, path: [
            ("Dharampur", 0), ("Rispana", 10), ("ISBT", 18), ("Rajpur Road", 28),
            ("Clock Tower", 38), ("Campus", 50)]),
        makeRoute(5, "R5", "Campus → Rajpur Road", .fromCampus, .active, km: 15.0, path: [
            ("Campus", 0), ("Majra", 6), ("Ballupur Chowk", 12), ("Clock Tower", 20),
            ("Jakhan", 28), ("Rajpur Road", 35)]),
        makeRoute(6, "R6", "Rajpur Road → Campus", .toCampus, .active, km: 15.0, path: [
            ("Rajpur Road", 0), ("Jakhan", 7), ("Clock Tower", 15), ("Ballupur Chowk", 23),
            ("Majra", 29), ("Campus", 35)]),
        makeRoute(7, "R7", "Parking → Kargi", .fromCampus, .active, km: 9.0, path: [
            ("Parking", 0), ("Gate 2", 3), ("Prem Nagar", 7), ("Majra", 12),
            ("Ballupur Chowk", 17), ("ISBT", 22), ("Kargi", 32)]),
        makeRoute(8, "R8", "Rispana → Campus", .toCampus, .active, km: 14.0, path: [
            ("Rispana Bridge", 0), ("ISBT", 12), ("Clock Tower", 25),
            ("Railway Station", 33), ("Campus", 40)]),
        makeRoute(9, "R9", "Railway Station → Campus", .toCampus, .active, km: 11.0, path: [
            ("Railway Station", 0), ("Clock Tower", 8), ("Ballupur Chowk", 15),
            ("Majra", 22), ("Campus", 30)]),
        makeRoute(10, "R10", "Campus → Dharampur", .fromCampus, .active, km: 16.0, path: [
            ("Campus", 0), ("Majra", 6), ("Clock Tower", 16), ("ISBT", 28),
            ("Rispana", 36), ("Dharampur", 46)]),
        makeRoute(11, "R11", "Kargi → Campus", .toCampus, .active, km: 9.0, path: [
            ("Kargi", 0), ("ISBT", 10), ("Ballupur Chowk", 18), ("Majra", 24),
            ("Prem Nagar", 28), ("Campus", 34)]),
        makeRoute(12, "R12", "Doiwala → Campus", .toCampus, .active, km: 24.0, path: [
            ("Doiwala", 0), ("Selaqui", 15), ("Prem Nagar", 32), ("Campus", 45)]),
        // inactive, no distance, no polyline
        makeRoute(13, "R13", "Campus → Doiwala", .fromCampus, .inactive, km: nil, withPolyline: false, path: [
            ("Campus", 0), ("Prem Nagar", 12), ("Selaqui", 30), ("Doiwala", 45)]),
        makeRoute(14, "R14", "Campus → Railway Station", .fromCampus, .active, km: 11.0, path: [
            ("Campus", 0), ("Majra", 7), ("Ballupur Chowk", 14), ("Clock Tower", 22),
            ("Railway Station", 30)]),

        // DIT
        makeRoute(21, "D1", "Araghar → DIT Campus", .toCampus, .active, km: 18.0, university: ditID, path: [
            ("Araghar", 0), ("Sahastradhara Crossing", 12), ("Mussoorie Diversion", 22), ("DIT Campus", 30)]),
        makeRoute(22, "D2", "DIT Campus → Araghar", .fromCampus, .active, km: 18.0, university: ditID, path: [
            ("DIT Campus", 0), ("Mussoorie Diversion", 8), ("Sahastradhara Crossing", 18), ("Araghar", 30)])
    ]

    static let routeById: [Route.ID: Route] = Dictionary(uniqueKeysWithValues: routes.map { ($0.id, $0) })

    /// Lookup by route code: route("R7")
    static func route(_ code: String) -> Route {
        routes.first { $0.code == code }!
    }
}
