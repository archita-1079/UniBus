//
//  BusCard.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

enum Status
{
    case ontheway;
    case boarding;
    case gone;
    
    var label: String {
        switch(self)
        {
        case .ontheway: return "On The Way"
        case .boarding: return "Boarding"
        case .gone: return "Gone"
        }
    }
}

struct Time
{
    let hour: Int;
    let minute: Int;
}

struct BusCard: View {
    
    let busNumber: Int
    let busStatus: Status
    let time: TimeOfDay?
    let pickUp: String?
    let route: String?
    
    init(busNumber: Int, busStatus: Status, time: TimeOfDay? = nil, pickUp: String? = nil, route: String? = nil)
    {
        self.busNumber = busNumber
        self.busStatus = busStatus
        self.time = time
        self.pickUp = pickUp
        self.route = route
    }
    
    private var busColor: Color
    {
        switch(self.busStatus)
        {
        case .ontheway:
            return AppColor.primary
        case .boarding:
            return AppColor.accent
        case .gone:
            return AppColor.primaryTint
        }
    }
    private var busIconColor: Color
    {
        switch(self.busStatus)
        {
        case .ontheway:
            return AppColor.surface
        case .boarding:
            return AppColor.textPrimary
        case .gone:
            return AppColor.textSecondary
        }
    }
    
    private var tagType: TagType
    {
        switch(self.busStatus)
        {
        case .ontheway:
            return TagType.secondary
        case .boarding:
            return TagType.accent
        case .gone:
            return TagType.danger
        }
    }
    private var tagText: String
    {
        switch(self.busStatus)
        {
        case .ontheway:
            return "On The Way"
        case .boarding:
            return "Boarding"
        case .gone:
            return "Gone"
        }
    }
    
    var body: some View
    {
        HStack(spacing: Spacing.md)
        {
            RoundedRectangle(cornerRadius: 16)
                .frame(width: 52,height: 52)
                .foregroundColor(busColor)
                .overlay{
                    Image(systemName: "bus.fill")
                        .resizable()
                        .frame(width: 28,height: 28)
                        .foregroundColor(busIconColor)
                }
            
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                HStack(spacing: Spacing.sm)
                {
                    Text("Bus \(busNumber)")
                        .font(AppFont.headline)
                    if (busStatus != .gone)
                    {
                        Tag(text: tagText, type: tagType)
                    }
                }
                
                if let time = self.time
                {
                    if(busStatus == .ontheway)
                    {
                        Text("ETA: \(time.hour):\(time.minute)")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                    else if(busStatus == .boarding)
                    {
                        Text("ETD: \(time.hour):\(time.minute)")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        
                        if let pickUp = self.pickUp
                        {
                            Text("Pickup: \(pickUp)")
                                .font(AppFont.caption)
                                .foregroundStyle(AppColor.textSecondary)
                        }
                    }
                }
                
              
                if(busStatus == .gone)
                {
                    if let route = self.route
                    {
                        Text(route)
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            if (busStatus != .gone)
            {
                Image(systemName: "location")
                    .frame(width: 22, height: 22)
                    .foregroundColor( self.busStatus == .ontheway ? AppColor.primary : AppColor.textSecondary)
            }
            
        }
        .frame(maxWidth: .infinity)
        .cardStyle(padding: Spacing.lg, border: AppColor.border)
    }
}

#Preview {
    BusCard( busNumber: 24, busStatus: .ontheway, time: .init(hour: 7, minute: 15), route: "1->2")
}
