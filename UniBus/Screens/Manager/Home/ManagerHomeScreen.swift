//
//  ManagerHome.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import SwiftUI

struct BusChipData: Identifiable, Hashable
{
    let id: Bus.ID;
    
    let title: String; // "Bus 18 • Suresh"
    let isWarning: Bool;
}

struct ScheduleData: Identifiable
{
    let id: ScheduleEntry.ID;
    
    let routeName: String; // Parking -> Kargi
    let departureText: String; // 8:30 AM
    let source: ScheduleEntrySource;
    let buses: [BusChipData];
    let issues: [String]
    
    var hasIssue: Bool { !self.issues.isEmpty; }
}

struct ConflictBanner: View
{
    @Environment(Router<ManagerRoute>.self) private var router
    
    let issue: String

    var body: some View
    {
            HStack(spacing: Spacing.sm)
            {
                Image(systemName: "exclamationmark.triangle")
                    .font(AppFont.caption);
                
                Text(issue)
                    .font(AppFont.caption)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading);
                
                Button(action: {
                    self.router.push(.fixassignment)
                }) {
                    Text("Fix")
                        .font(AppFont.bodyStrong)
                        .padding(.horizontal, Spacing.xs);
                }
                .buttonStyle(.plain)
            }
            .foregroundStyle(AppColor.danger)
            .background(
                AppColor.dangerTint,
                in: RoundedRectangle(
                    cornerRadius: Radius.md,
                    style: .continuous
                )
            );
    }
}

struct ScheduleCard: View
{
    @State
    private var showSheet: Bool = false
    
    let data: ScheduleData;
    
    var body: some View
    {
        VStack
        {
            HStack
            {
                VStack(alignment: .leading)
                {
                    Text(data.routeName)
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary);
                    
                    Text("Leaves \(data.departureText)")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }
                
                Spacer();
                
                Tag(text: "Usual plan", type: .success);
            }
            
            ScrollView(.horizontal, showsIndicators: false)
            {
                HStack
                {
                    ForEach(self.data.buses)
                    { bus in
                        Tag(text: bus.title, type: .secondary)
                    }
                    
                    Button(action: {
                        self.showSheet = true
                    }) {
                        Image(systemName: "plus")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xs)
                            .overlay
                            {
                                RoundedRectangle(cornerRadius: Radius.lg)
                                    .stroke(AppColor.border, lineWidth: 1);
                            }
                    }
                }
            }
            
            if(self.data.hasIssue)
            {
                VStack
                {
                    ForEach(self.data.issues, id: \.self)
                    { issue in
                        ConflictBanner(issue: issue)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Spacing.md)
                .background(AppColor.dangerTint)
                .cornerRadius(Radius.md)
            }
        }
        .sheet(isPresented: $showSheet )
        {
            Text(self.data.routeName)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(border: self.data.hasIssue ? AppColor.danger : AppColor.border);
    }
}

struct ManagerHomeScreen: View
{
    @Environment(Router<ManagerRoute>.self) private var router;
    
    @State
    private var searchText: String = "";
    
    private var scheduleData: [ScheduleData] = MockData.scheduleData();
    
    var body: some View
    {
        VStack
        {
            HStack
            {
                VStack(alignment: .leading)
                {
                    Text("Graphic Era University")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                    Text("Schedule")
                        .screenTitle();
                }
                
                Spacer();
                
                    Text("K")
                        .bold()
                        .frame(width: 50, height: 50)
                        .foregroundStyle(AppColor.surface)
                        .background(AppColor.primary)
                        .cornerRadius(99)
                        .onTapGesture {
                            self.router.push(.profile);
                        };
            }
            
            VStack(spacing: Spacing.md)
            {
                CTextField(
                    title: "",
                    placeholder: "Search route, bus or driver",
                    isSecure: false,
                    text: self.$searchText,
                    icon: "magnifyingglass"
                )
            }
            
            ScrollView(.vertical, showsIndicators: false)
            {
                VStack(spacing: Spacing.md)
                {
                    ForEach(self.scheduleData)
                    { schedule in
                        
                        NavigationLink(value: ManagerRoute.addoreditassignment(type: .edit))
                        {
                            ScheduleCard(data: schedule);
                        }
                    }
                }
                
                NavigationLink(value: ManagerRoute.addoreditassignment(type: .add))
                {
                    HStack
                    {
                        Image(systemName: "plus");
                        Text("Add Assignment")
                    }
                    .foregroundStyle(AppColor.primary)
                    .padding(.vertical, Spacing.lg);
                }
            }
            
            CButton(
                text: "Publish Schedule",
                type: .primary,
                action: {() -> Void in}
            );
        }
        .padding(Spacing.lg)
        .background(AppColor.background);
    }
}
