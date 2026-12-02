//
//  University.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    // MARK: - IDs
    static let geuID: University.ID = MockID.make(MockKind.university, 1)   // main university, has all the data
    static let ditID: University.ID = MockID.make(MockKind.university, 2)   // small second tenant (isolation tests)
    static let hzuID: University.ID = MockID.make(MockKind.university, 3)   // inactive university

    // MARK: - Universities
    static let universities: [University] = [
        University(
            id: geuID,
            name: "Graphic Era University",
            emailDomains: ["geu.ac.in", "gehu.ac.in"],
            operatingDays: Set(Weekday.allCases.filter { $0 != .sunday }),            // Mon–Sat
            departureTimes: [t(8), t(11), t(16, 30), t(18)],
            rules: OperatingRules(),                                                  // defaults 30 / 120 / 3 / true
            isActive: true
        ),
        University(
            id: ditID,
            name: "DIT University",
            emailDomains: ["dituniversity.edu.in"],
            operatingDays: [.monday, .tuesday, .wednesday, .thursday, .friday],       // Mon–Fri
            departureTimes: [t(7, 45), t(9, 30), t(15), t(17, 15)],
            rules: OperatingRules(seatReportExpiryMinutes: 20,
                                  destinationReportExpiryMinutes: 90,
                                  flagRouteMismatchAfterFalseReports: 5,
                                  autoExpireOutdatedReports: true),
            isActive: true
        ),
        University(
            id: hzuID,
            name: "Himgiri Zee University",
            emailDomains: ["hzu.ac.in"],
            operatingDays: Set(Weekday.allCases.filter { $0 != .sunday }),
            departureTimes: [t(8, 15), t(16)],
            rules: OperatingRules(seatReportExpiryMinutes: 45,
                                  destinationReportExpiryMinutes: 180,
                                  flagRouteMismatchAfterFalseReports: 3,
                                  autoExpireOutdatedReports: false),
            isActive: false                                                           // inactive tenant
        )
    ]

    // MARK: - Pickup spots
    static let pickupSpots: [PickupSpot] = [
        // Graphic Era (6)  – last one is inactive and has no location
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 1), universityId: geuID, name: "Ground",
                   location: GeoPoint(latitude: 30.2692, longitude: 77.9938), isActive: true),
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 2), universityId: geuID, name: "Gate 2",
                   location: GeoPoint(latitude: 30.2686, longitude: 77.9955), isActive: true),
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 3), universityId: geuID, name: "Hill University",
                   location: GeoPoint(latitude: 30.2711, longitude: 77.9969), isActive: true),
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 4), universityId: geuID, name: "Silver Jublee",
                   location: GeoPoint(latitude: 30.2678, longitude: 77.9921), isActive: true),
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 5), universityId: geuID, name: "Deemed",
                   location: GeoPoint(latitude: 30.2703, longitude: 77.9912), isActive: true),
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 6), universityId: geuID, name: "Old Parking",
                   location: nil, isActive: false),

        // DIT (2)
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 7), universityId: ditID, name: "DIT Main Gate",
                   location: GeoPoint(latitude: 30.3958, longitude: 78.0728), isActive: true),
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 8), universityId: ditID, name: "DIT Parking",
                   location: GeoPoint(latitude: 30.3949, longitude: 78.0735), isActive: true),

        // HZU (1)
        PickupSpot(id: MockID.make(MockKind.pickupSpot, 9), universityId: hzuID, name: "HZU Gate",
                   location: GeoPoint(latitude: 30.4010, longitude: 77.9902), isActive: true)
    ]

    static func pickupSpot(_ name: String) -> PickupSpot {
        pickupSpots.first { $0.name == name }!
    }
}
