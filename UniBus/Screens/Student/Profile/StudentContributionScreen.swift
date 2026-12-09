//
//  StudentContributionScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI
import Foundation

extension Date {
    func relativeTimestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter.string(from: self)
    }
}

struct StudentContributionData: Identifiable
{
    enum StudentContibutionTagType
    {
        case confirmed;
        case disputed;
        case pending;
        
        var label: String
        {
            switch(self)
            {
            case .confirmed: return "Confirmed"
            case .disputed: return "Disputed"
            case .pending:  return "Pending"
            }
        }
        
        var tagType: TagType {
            switch(self)
            {
            case .confirmed: return .success
            case .disputed: return  .danger
            case .pending:  return .accent
            }
        }
    }
    
    let id = UUID()
    
    let busNumber: Int
    let confirmStatus: StudentContibutionTagType
    let busDestination: Route?
    let busSeatCapacity: Capacity?
    let date: Date
    
    init(busNumber: Int,confirmStatus: StudentContibutionTagType, busDestination: Route? = nil, busSeatCapacity: Capacity? = nil, date: Date)
    {
        self.busNumber = busNumber
        self.confirmStatus = confirmStatus
        self.busDestination = busDestination
        self.busSeatCapacity = busSeatCapacity
        self.date = date
    }
}

struct StudentContributionScreen: View
{
    @State
    private var reports: Int = 14
    @State
    private var contributions: Int = 32
    @State
    private var points: Int = 46
    @State
    private var badges: [Badge] = [.helper, .regular, .top10];
    
    let data: [StudentContributionData] = [
        StudentContributionData(
            busNumber: 24,
            confirmStatus: .confirmed,
            busDestination: MockData.route("R7"),
            date: Date()
        ),
        StudentContributionData(
            busNumber: 24,
            confirmStatus: .confirmed,
            busSeatCapacity: .full,
            date: Date()
        ),
        StudentContributionData(
            busNumber: 7,
            confirmStatus: .disputed,
            busDestination: MockData.route("R8"),
            date: Date()
        ),
        StudentContributionData(
            busNumber: 18,
            confirmStatus: .pending,
            busDestination: MockData.route("R3"),
            date: Date()
        )]
    
    
    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            Text("My Contributions")
                .screenTitle()
            
            LazyVGrid(columns: [GridItem(.flexible()),GridItem(.flexible()),GridItem(.flexible())])
            {
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text("\(reports)")
                        .font(AppFont.largeTitle)
                        .foregroundColor(AppColor.primary)
                    Text("Reports")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle(background: AppColor.primaryTint)
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text("\(contributions)")
                        .font(AppFont.largeTitle)
                        .foregroundColor(AppColor.warning)
                    Text("Confirmations")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle(background: AppColor.warningTint)
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text("\(points)")
                        .font(AppFont.largeTitle)
                        .foregroundColor(AppColor.textPrimary)
                    Text("Points")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle(background: AppColor.surface)
            }
            
            Section
            {
                HStack
                {
                    ForEach(badges, id: \.self)
                    {
                        badge in
                        Tag(text: badge.rawValue, type: .badge)
                    }
                    Spacer()
                }
            } header: {
                Text("BADGES")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Section
            {
                VStack(spacing: Spacing.sm)
                {
                    ForEach(data)
                    {
                        data in
                        
                        HStack
                        {
                            VStack(alignment: .leading,spacing: Spacing.xs)
                            {
                                if let route = data.busDestination
                                {
                                    Text("Bus \(data.busNumber) • \(route.name)")
                                        .font(AppFont.bodyStrong)
                                }
                                else if let capacity = data.busSeatCapacity
                                {
                                    Text(
                                        "Bus \(data.busNumber) • Seats: \(capacity.label) "
                                    )
                                        .font(AppFont.bodyStrong)
                                }
                                Text("\(data.date.relativeTimestamp())")
                                    .font(AppFont.caption)
                                    .foregroundStyle(AppColor.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            
                            
                            Tag(text: data.confirmStatus.label, type: data.confirmStatus.tagType)
                        }
                        .frame(maxWidth: .infinity)
                        .cardStyle(padding: Spacing.lg)
                    }
                }
            } header: {
                Text("HISTORY")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            
            Spacer()
        }
        .screenStyle()
    }
}

#Preview
{
    StudentContributionScreen()
}
