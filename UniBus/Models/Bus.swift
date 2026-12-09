//
//  Fleet.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import Foundation

// MARK: - Driver
struct Driver: Identifiable, Hashable, Codable, Sendable
{
    typealias ID = EntityID<Driver>;
    
    let id: ID;
    let universityId: University.ID;
    
    var name: String;
    var phone: String; // "+91 87690 34567"
    var licenceValidTill: Date?;
    var isActive: Bool;
}

// MARK: - Fleet
enum BusStatus: String, Codable, Hashable, Sendable
{
    case active;
    case service; // cannot be assign
}

struct Bus: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<Bus>;
    
    let id: ID;
    let universityId: University.ID;
    
    var number: Int; // 24
    var plateNumber: String; // "UK07 AB 3456"
    var model: String?;
    var defaultDriverId: Driver.ID?;
    var pickupSpotId: PickupSpot.ID?;
    var status: BusStatus;
}

enum BusLiveState: Codable, Hashable, Sendable
{
    case onTheWay;
    case departs(TimeOfDay);
    case idle;
    case inService;
}
