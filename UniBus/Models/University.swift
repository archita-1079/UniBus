//
//  University.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import Foundation

struct Time: Codable
{
    let hour: Int;
    let minute: Int;
}

struct University: Identifiable, Codable
{
    let id: UUID;
    
    let name: String;
    var emailDomains: [String]; /// [ geu.ac.in, gehu.ac.in ]
    var departureTimings: [Time]; /// 24-hour format i.e. [8:00, 14:00]
    var pickupStops: [String];
    
    let managers: [UUID]
    
}
