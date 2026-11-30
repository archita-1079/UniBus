//
//  Trip.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

enum TripDirection: String, CaseIterable, Identifiable, Hashable {
    case toCampus
    case toHome
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .toCampus: return "Going to campus"
        case .toHome: return "Going home"
        }
    }
    
    var shortTitle: String {
        switch self {
        case .toCampus: return "To campus"
        case .toHome: return "To home"
        }
    }
}


enum TripStatus: String, Hashable {
    case onTime
    case delayed
    case notRunning
    case unverified
    
    var title: String {
        switch self {
        case .onTime: return "On time"
        case .delayed: return "Delayed"
        case .notRunning: return "Not running"
        case .unverified: return "Unverified"
        }
    }
  
}

struct Trip: Identifiable
{
    let id: UUID
    var bus: Fleet
    var route: Route
    var departure: Date
    var direction: TripDirection
    var status: TripStatus
    var reportCount: Int
    var isLive: Bool
    
    var etaText: String {
        let minutes = max(Int(departure.timeIntervalSinceNow / 60), 0)
        return minutes == 0 ? "Now" : "in \(minutes) min"
    }
}
