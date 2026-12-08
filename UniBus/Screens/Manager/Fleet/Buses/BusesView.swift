//
//  BusesView.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct BusCardManagerData: Identifiable
{
    enum BusCardManagerTagType
    {
        case ontheway;
        case departs(time: TimeOfDay);
        case service;
        case idle;
    }
    
    let id = UUID();
    
    var busNumber: Int;
    var busPlate: String;
    var busDriver: String?;
    var route: String;
    var tag: BusCardManagerTagType;
}

struct BusCardManager: View
{
    let data: BusCardManagerData;
    
    var body: some View
    {
        HStack(spacing: Spacing.xs)
        {
            Text("\(self.data.busNumber)")
                .bold()
                .frame(width: 50, height: 50)
                .foregroundStyle(AppColor.surface)
                .background(AppColor.primary)
                .cornerRadius(Radius.md);
            
            VStack(alignment: .leading)
            {
                Text(self.data.busPlate)
                    .font(AppFont.headline);
                Text("\(self.data.busDriver ?? "No Driver") • \(self.data.route)")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
            }
            
            Spacer();
            
            switch(self.data.tag)
            {
            case .ontheway:
                Tag(text: "One the way", type: .secondary);
            case .departs(let time):
                Tag(text: "Departs \(time.scheduleText)", type: .accent);
            case .service:
                Tag(text: "In service", type: .danger);
            case .idle:
                Tag(text: "Idle", type: .primary);
            }
            
            Image(systemName: "chevron.right")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .cardStyle();
    }
}

struct BusesView: View
{
    @Environment(Router<ManagerRoute>.self)
    private var router;
    
    @State
    private var searchText: String = "";
    
    @State
    private var buses: [BusCardManagerData] = [
        BusCardManagerData(
            busNumber: 101,
            busPlate: "UK 07 PA 1234",
            busDriver: "Rajesh Sharma",
            route: "R1",
            tag: .ontheway
        ),
        BusCardManagerData(
            busNumber: 204,
            busPlate: "UK 07 PA 5678",
            busDriver: "Vikram Negi",
            route: "R2",
            tag: .departs(time: TimeOfDay(hour: 10, minute: 30))
        ),
        BusCardManagerData(
            busNumber: 305,
            busPlate: "UK 07 PA 9012",
            busDriver: "Amit Verma",
            route: "R3",
            tag: .service
        ),
        BusCardManagerData(
            busNumber: 412,
            busPlate: "UK 07 PA 3456",
            busDriver: nil, // Unassigned driver for an idle bus
            route: "R4",
            tag: .idle
        ),
        BusCardManagerData(
            busNumber: 508,
            busPlate: "UK 07 PA 7890",
            busDriver: "Suresh Rawat",
            route: "R5",
            tag: .departs(time: TimeOfDay(hour: 14, minute: 15))
        )
    ];
    
    var body: some View
    {
        VStack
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
                ForEach(self.buses)
                { bus in
                    BusCardManager(data: bus)
                        .onTapGesture {
                            self.router.push(.addoreditbus(type: .edit));
                        };
                }
            }
        }
    }
}

#Preview {
    ManagerFleetScreen()
        .environment(Router<ManagerRoute>());
}
