//
//  StudentContributionScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct StudentContributionData: Identifiable
{
    private enum StudentContibutionTagType
    {
        case confirmed;
        case disputed;
        case pending;
    }
    
    let id = UUID()
    
    let busNumber: Int
    let busDestination: String?
    let busSeatCapacity: String?
    
    var reports: Int
    var contributions: Int
    var points: Int
}

struct StudentContributionScreen: View
{
    var body: some View
    {
        
    }
}
