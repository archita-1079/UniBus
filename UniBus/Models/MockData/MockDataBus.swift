//
//  Bus.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import Foundation

extension MockData {

    // MARK: - Drivers
    private static func licence(_ year: Int, _ month: Int, _ day: Int = 28) -> Date {
        MockClock.date(year, month, day)
    }

    /// 14 Graphic Era drivers. Includes: licence expiring soon (Dinesh), licence already expired (Harish),
    /// no licence date (Sandeep) and an inactive ex-driver (Bhupendra).
    static let geuDrivers: [Driver] = {
        let seeds: [(name: String, phone: String, licence: Date?, active: Bool)] = [
            ("Ramesh Kumar",       "+91 98765 12345", licence(2029, 6, 30),  true),
            ("Suresh Negi",        "+91 98765 22334", licence(2028, 3, 31),  true),
            ("Mohan Singh",        "+91 98765 33445", licence(2027, 9, 15),  true),
            ("Pawan Rawat",        "+91 98765 55667", licence(2030, 1, 20),  true),
            ("Dinesh Bisht",       "+91 98765 44556", licence(2027, 1, 10),  true),    // expires soon
            ("Harish Chand",       "+91 98765 66778", licence(2026, 11, 15), true),    // already expired
            ("Manoj Thapa",        "+91 98765 77889", licence(2029, 2, 28),  true),    // drives buses 29 and 33
            ("Vijay Panwar",       "+91 98765 88990", licence(2028, 8, 12),  true),
            ("Sandeep Joshi",      "+91 98765 99001", nil,                   true),    // no licence date
            ("Anil Gusain",        "+91 98764 11223", licence(2031, 4, 5),   true),
            ("Rajesh Bhatt",       "+91 98764 22334", licence(2028, 12, 18), true),
            ("Kuldeep Rana",       "+91 98764 33445", licence(2029, 10, 25), true),
            ("Naveen Chauhan",     "+91 98764 44556", licence(2027, 5, 9),   true),
            ("Bhupendra Kandari",  "+91 98764 55667", licence(2026, 2, 14),  false)    // inactive
        ]
        return seeds.enumerated().map { (i, s) -> Driver in
            Driver(id: MockID.make(MockKind.driver, i + 1), universityId: geuID,
                   name: s.name, phone: s.phone, licenceValidTill: s.licence, isActive: s.active)
        }
    }()

    static let ditDrivers: [Driver] = [
        Driver(id: MockID.make(MockKind.driver, 21), universityId: ditID, name: "Gopal Semwal",
               phone: "+91 97110 10101", licenceValidTill: licence(2029, 7, 1), isActive: true),
        Driver(id: MockID.make(MockKind.driver, 22), universityId: ditID, name: "Lalit Mehra",
               phone: "+91 97110 20202", licenceValidTill: licence(2028, 11, 1), isActive: true),
        Driver(id: MockID.make(MockKind.driver, 23), universityId: ditID, name: "Prakash Dobhal",
               phone: "+91 97110 30303", licenceValidTill: nil, isActive: false)
    ]

    static let hzuDrivers: [Driver] = [
        Driver(id: MockID.make(MockKind.driver, 31), universityId: hzuID, name: "Tejpal Rawat",
               phone: "+91 96340 40404", licenceValidTill: licence(2027, 3, 1), isActive: false)
    ]

    static let drivers: [Driver] = geuDrivers + ditDrivers + hzuDrivers

    static func driver(named name: String) -> Driver {
        drivers.first { $0.name == name }!
    }

    static let driverById: [Driver.ID: Driver] = Dictionary(uniqueKeysWithValues: drivers.map { ($0.id, $0) })

    // MARK: - Buses
    /// 20 Graphic Era buses. Covers: service status (28), active without driver (7, 22, 26, 35),
    /// bus whose default driver is inactive (25), two buses sharing one driver (29 & 33),
    /// no model (14, 35), a pickup spot or none (14, 26, 35 have no pickup spot).
    static let geuBuses: [Bus] = {
        let seeds: [(number: Int, plate: String, model: String?, driver: String?, spot: String?, status: BusStatus)] = [
            (7,  "UK07 GH 3456", "Ashok Leyland Lynx",  nil,                  "Silver Jublee",   .active),
            (9,  "UK07 NP 4410", "Eicher Skyline",      "Vijay Panwar",       "Ground",          .active),
            (11, "UK07 QR 9021", "Force Traveller",     "Sandeep Joshi",      "Gate 2",          .active),
            (12, "UK07 EF 8012", "Tata Starbus",        "Mohan Singh",        "Hill University", .active),
            (14, "UK07 ST 1187", nil,                   "Anil Gusain",        nil,               .active),
            (15, "UK07 UV 6035", "Tata Starbus",        "Rajesh Bhatt",       "Silver Jublee",   .active),
            (17, "UK07 WX 7742", "Mahindra Tourister",  "Kuldeep Rana",       "Deemed",          .active),
            (18, "UK07 CD 5678", "Tata Starbus",        "Suresh Negi",        "Ground",          .active),
            (19, "UK07 YZ 2290", "Eicher Skyline",      "Naveen Chauhan",     "Gate 2",          .active),
            (21, "UK07 AC 3318", "Ashok Leyland Lynx",  "Harish Chand",       "Hill University", .active),
            (22, "UK07 BD 5509", "Tata Starbus",        nil,                  "Ground",          .active),
            (24, "UK07 AB 1234", "Tata Starbus",        "Ramesh Kumar",       "Gate 2",          .active),
            (25, "UK07 EG 8876", "Force Traveller",     "Bhupendra Kandari",  "Deemed",          .active),
            (26, "UK07 FH 4401", "Tata Starbus",        nil,                  nil,               .active),
            (27, "UK07 LM 2211", "Tata Starbus",        "Dinesh Bisht",       "Gate 2",          .active),
            (28, "UK07 GJ 3370", "Eicher Skyline",      nil,                  "Hill University", .service),
            (29, "UK07 HK 6618", "Mahindra Tourister",  "Manoj Thapa",        "Deemed",          .active),
            (31, "UK07 JK 7788", "Tata Starbus",        "Pawan Rawat",        "Silver Jublee",   .active),
            (33, "UK07 NM 1904", "Force Traveller",     "Manoj Thapa",        "Gate 2",          .active),
            (35, "UK07 PQ 7253", nil,                   nil,                  nil,               .active)
        ]
        return seeds.enumerated().map { (i, s) -> Bus in
            Bus(id: MockID.make(MockKind.bus, i + 1), universityId: geuID,
                number: s.number, plateNumber: s.plate, model: s.model,
                defaultDriverId: s.driver.map { driver(named: $0).id },
                pickupSpotId: s.spot.map { pickupSpot($0).id },
                status: s.status)
        }
    }()

    static let ditBuses: [Bus] = [
        Bus(id: MockID.make(MockKind.bus, 21), universityId: ditID, number: 1, plateNumber: "UK07 DT 1001",
            model: "Tata Starbus", defaultDriverId: driver(named: "Gopal Semwal").id,
            pickupSpotId: pickupSpot("DIT Main Gate").id, status: .active),
        Bus(id: MockID.make(MockKind.bus, 22), universityId: ditID, number: 2, plateNumber: "UK07 DT 1002",
            model: "Eicher Skyline", defaultDriverId: driver(named: "Lalit Mehra").id,
            pickupSpotId: pickupSpot("DIT Parking").id, status: .active),
        Bus(id: MockID.make(MockKind.bus, 23), universityId: ditID, number: 3, plateNumber: "UK07 DT 1003",
            model: nil, defaultDriverId: nil,
            pickupSpotId: nil, status: .service)
    ]

    static let hzuBuses: [Bus] = [
        Bus(id: MockID.make(MockKind.bus, 31), universityId: hzuID, number: 5, plateNumber: "UK07 HZ 5005",
            model: "Force Traveller", defaultDriverId: driver(named: "Tejpal Rawat").id,
            pickupSpotId: pickupSpot("HZU Gate").id, status: .active)
    ]

    static let buses: [Bus] = geuBuses + ditBuses + hzuBuses

    static let busById: [Bus.ID: Bus] = Dictionary(uniqueKeysWithValues: buses.map { ($0.id, $0) })

    /// Lookup by the number printed on the bus (unique across the mock data).
    static func bus(_ number: Int) -> Bus {
        buses.first { $0.number == number }!
    }

    // MARK: - BusLiveState (derived from today's trips – see MockData+Trips.swift)
    /// One example of every case, handy for previews of a single row.
    static let busLiveStateSamples: [BusLiveState] = [.onTheWay, .departs(t(8, 30)), .idle, .inService]
}
