//
//  ManagerProfile.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerProfileScreen: View
{
    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            Text("Profile")
                .screenTitle();
            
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
                    ProfileItem(icon: "clock", title: "Activity");
                }
                NavigationLink(value: ManagerRoute.insights)
                {
                    ProfileItem(icon: "graph.2d", title: "Insights");
                }
            }
            
            
            VStack(alignment: .leading)
            {
                Text("CAMPUS DEPARTURES")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
                
                NavigationLink(value: ManagerRoute.departuretimings)
                {
                    ProfileItem(
                        icon: "clock",
                        title: "Departure timmings",
                        subTitle: "8:00 AM • 11:00 AM • 4:30 PM",
                        showArrow: true
                    );
                }
                
                NavigationLink(value: ManagerRoute.pickupstops)
                {
                    ProfileItem(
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
                    ProfileItem(
                        icon: "square.and.arrow.up",
                        title: "Upload Excel Sheets",
                        subTitle: "Add more or replace with new sheets",
                        showArrow: true
                    );
                }
                
                NavigationLink(value: ManagerRoute.exportexcel)
                {
                    ProfileItem(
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
                    ProfileItem(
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
