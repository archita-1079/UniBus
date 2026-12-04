//
//  ManagerProfile.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerProfileItem: View
{
    let icon: String;
    let title: String;
    let subTitle: String?;
    let showArrow: Bool;
    
    init(icon: String, title: String, subTitle: String? = nil, showArrow: Bool = false)
    {
        self.icon = icon;
        self.title = title;
        self.subTitle = subTitle;
        self.showArrow = showArrow;
    }
    
    var body: some View
    {
        HStack(spacing: Spacing.lg)
        {
            Image(systemName: self.icon)
                .foregroundStyle(AppColor.primary)
                .bold()
                .padding(Spacing.sm)
                .background(AppColor.primaryTint)
                .cornerRadius(99);
            
            VStack(alignment: .leading)
            {
                Text(self.title)
                    .font(AppFont.headline);
                
                if let subTitle = self.subTitle
                {
                    Text(subTitle)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }
            }
            
            Spacer();
            
            if showArrow
            {
                Image(systemName: "chevron.right")
                    .foregroundStyle(AppColor.textSecondary);
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle();
    }
}

struct ManagerProfileScreen: View
{
    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            HStack(spacing: Spacing.lg)
            {
                Text("GEU")
                    .frame(width: 55, height: 55)
                    .aspectRatio(1, contentMode: .fit)
                    .foregroundStyle(AppColor.textPrimary)
                    .background(AppColor.accent)
                    .cornerRadius(Radius.lg)
                    .bold();
                
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text("Graphic Era University")
                        .font(AppFont.headline);
                    VStack(alignment: .leading)
                    {
                        Text("geu.ac.in");
                        Text("Operating Mon-Sat");
                    }
                    .font(AppFont.caption)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.lg)
            .background(AppColor.primary)
            .foregroundStyle(AppColor.surface)
            .cornerRadius(Radius.xl);
            
            VStack(alignment: .leading)
            {
                Text("Kartik Arora")
                    .foregroundStyle(AppColor.textPrimary)
                    .font(AppFont.headline);
                Text("kartikarora@geu.ac.in")
                    .foregroundStyle(AppColor.textSecondary)
                    .font(AppFont.caption);
            }
            .frame(maxWidth: .infinity, alignment: .leading);
            
            HStack(spacing: Spacing.sm)
            {
                NavigationLink(value: ManagerRoute.activity)
                {
                    ManagerProfileItem(icon: "clock", title: "Activity");
                }
                NavigationLink(value: ManagerRoute.insights)
                {
                    ManagerProfileItem(icon: "graph.2d", title: "Insights");
                }
            }
            
            
            VStack(alignment: .leading)
            {
                Text("CAMPUS DEPARTURES")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
                
                NavigationLink(value: ManagerRoute.departuretimings)
                {
                    ManagerProfileItem(
                        icon: "clock",
                        title: "Departure timmings",
                        subTitle: "8:00 AM • 11:00 AM • 4:30 PM",
                        showArrow: true
                    );
                }
                
                NavigationLink(value: ManagerRoute.pickupstops)
                {
                    ManagerProfileItem(
                        icon: "location",
                        title: "Pickup spots",
                        subTitle: "Silver Jublee, Gate 2, Ground, Hill University",
                        showArrow: true
                    );
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading);
            
            VStack(alignment: .leading)
            {
                Text("DATA")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
                
                NavigationLink(value: ManagerRoute.uploadexcel)
                {
                    ManagerProfileItem(
                        icon: "square.and.arrow.up",
                        title: "Upload Excel Sheets",
                        subTitle: "Add more or replace with new sheets",
                        showArrow: true
                    );
                }
                
                NavigationLink(value: ManagerRoute.exportexcel)
                {
                    ManagerProfileItem(
                        icon: "square.and.arrow.down",
                        title: "Export",
                        subTitle: "Schedules and report • CSV or PDF",
                        showArrow: true
                    );
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading);
            
            VStack(alignment: .leading)
            {
                Text("OTHERS")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
                
                NavigationLink(value: ManagerRoute.createnewmanager)
                {
                    ManagerProfileItem(
                        icon: "person.2",
                        title: "Create New Transport Manager",
                        showArrow: true
                    );
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading);
            
            Spacer();
            
        }
        .buttonStyle(PlainButtonStyle())
        .navigationBarTitleDisplayMode(.large)
        .navigationTitle("Profile")
        .toolbar
        {
            ToolbarItem(placement: .topBarTrailing)
            {
                
                Button(action: {
                    
                }) {
                    NavigationLink(value: ManagerRoute.settings)
                    {
                        Image(systemName: "gear");
                    }
                }
            }
        }
        .padding(Spacing.lg)
        .background(AppColor.background);
    }
}

#Preview
{
    ManagerProfileScreen();
}
