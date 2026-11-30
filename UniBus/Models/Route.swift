//
//  Route.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import Foundation
import CoreLocation

struct PickupStop: Identifiable, Hashable
{
    let id: UUID
    var name: String;
    
    var latitude: Double;
    var longitude: Double;
    
    var coordinate: CLLocationCoordinate2D?
    {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct Route: Identifiable, Hashable
{
    let id: UUID;
    let universityId: UUID;
    
    var stops: [PickupStop]; // Id's of pickup stops
}
