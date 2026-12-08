//
//  DriversView.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct DriverData: Identifiable
{
    enum DriverDataTagType
    {
        case free;
        case assigned;
    }
    
    let id = UUID();
    
    var name: String;
    var phoneNumber: String;
    var tag: DriverDataTagType;
}

struct DriverCardManager: View
{
    var data: DriverData;
    
    var body: some View
    {
        HStack
        {
            Text("\(self.data.name.prefix(1))")
                .bold()
                .frame(width: 50, height: 50)
                .foregroundStyle(AppColor.textPrimary)
                .background(AppColor.accent)
                .cornerRadius(99);
            
            VStack(alignment: .leading)
            {
                Text(self.data.name)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary);
                Text(self.data.phoneNumber)
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
            }
            
            Spacer();
            
            switch (self.data.tag)
            {
            case .free:
                Tag(text: "Free", type: .accent);
            case .assigned:
                Tag(text: "Assigned", type: .secondary);
            }
        }
        .frame(maxWidth: .infinity)
        .cardStyle();
    }
}

struct DriversView: View
{
    @Environment(Router<ManagerRoute>.self)
    private var router;
    
    @State
    private var searchText: String = "";
    
    private var drivers: [DriverData] = [
        DriverData(
            name: "Rajesh Sharma",
            phoneNumber: "+91 98370 11223",
            tag: .assigned
        ),
        DriverData(
            name: "Vikram Negi",
            phoneNumber: "+91 94120 44556",
            tag: .assigned
        ),
        DriverData(
            name: "Amit Verma",
            phoneNumber: "+91 97600 77889",
            tag: .assigned
        ),
        DriverData(
            name: "Suresh Rawat",
            phoneNumber: "+91 98970 33445",
            tag: .assigned
        ),
        DriverData(
            name: "Manoj Bisht",
            phoneNumber: "+91 95570 66778",
            tag: .free
        ),
        DriverData(
            name: "Deepak Joshi",
            phoneNumber: "+91 96340 99001",
            tag: .free
        )
    ]
    
    var body: some View
    {
        CTextField(
            title: "",
            placeholder: "Search route, bus or driver",
            isSecure: false,
            text: self.$searchText,
            icon: "magnifyingglass"
        );
        
        ScrollView(.vertical, showsIndicators: false)
        {
            ForEach(self.drivers)
            { driver in
                DriverCardManager(data: driver);
            }
        }
    }
}

#Preview {
    ManagerFleetScreen()
        .environment(Router<ManagerRoute>());
}

