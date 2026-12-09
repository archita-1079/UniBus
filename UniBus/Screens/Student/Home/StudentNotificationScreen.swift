//
//  StudentNotificationScreen.swift
//  UniBus
//
//  Created by Archita Babbar on 05/12/26.
//

import SwiftUI
import Foundation

extension Date
{
    var alertTimestamp: String
    {
        let now = Date()
        let diff = Calendar.current.dateComponents([.minute, .hour], from: self, to: now)
        let minutes = diff.minute ?? 0
        let hours = diff.hour ?? 0
        
        if hours == 0
        {
            if minutes < 1
            {
                return "Just now"
            }
            else if minutes <= 59
            {
                return "\(minutes) min ago"
            }
        }
        
        if hours == 1 && minutes < 30
        {
            return "1 hour ago"
        }
        
        return self.formatted(date: .omitted, time: .shortened)
    }
}

struct StudentNotificationScreen: View
{
    
    let alerts: [Alert] = [
        Alert(
            id: Alert.ID(UUID()),
            kind: .danger,
            title: "Bus 12 cancelled today",
            message: "Manager",
            createdAt: Date(),
            isUnread: true
        ),
        Alert(
            id: Alert.ID(UUID()),
            kind: .warning,
            title: "Pickup change: Bus 18 now picks up at Ground",
            message: "Manager",
            createdAt: Date(),
            isUnread: true
        ),
        Alert(
            id: Alert.ID(UUID()),
            kind: .primary,
            title: "Bus 24 assigned to Campus ↔ Rajpur Road today",
            message: "Schedule change",
            createdAt: Date(),
            isUnread: false
        ),
        Alert(
            id: Alert.ID(UUID()),
            kind: .success,
            title: "Your report was confirmed: Bus 07 → Main Gate",
            message: "Report",
            createdAt: Date(),
            isUnread: false
        ),
        Alert(
            id: Alert.ID(UUID()),
            kind: .primary,
            title: "Reminder: Bus to Campus",
            message: "Every weekday",
            createdAt: Date(),
            isUnread: false
        )
    ]

    var body: some View
    {
        VStack
        {
            Text("Alerts")
                .screenTitle();
            
            ForEach(alerts)
            {
                alert in
                alertCard(for: alert)
            }
            
            Spacer()
        }
        .screenStyle()
    }
}

@ViewBuilder
func alertCard(for alert: Alert) -> some View
{
    let tag: ( tagMessage: String, tagType: TagType) =
    switch(alert.kind)
    {
    case .primary:  ("Schedule", .secondary)
    case .success:  ("Confirmed", .success)
    case .warning:  ("Pick Up", .accent)
    case .danger:   ("Cancelled", .danger)
    }
    
    let image: (icon: String, foregroundColor: Color, backgroundColor: Color) =
    switch(alert.kind)
    {
    case .primary:  ( "bus.fill", AppColor.primary, AppColor.primaryTint)
    case .success:  ( "checkmark", AppColor.success, AppColor.successTint)
    case .warning:  ( "mappin.and.ellipse", AppColor.warning, AppColor.warningTint)
    case .danger:   ( "multiply", AppColor.danger, AppColor.dangerTint)
    }
    
    HStack(spacing: Spacing.md)
    {
        Circle()
            .frame(width: 40)
            .foregroundColor(image.backgroundColor)
            .overlay {
                Image(systemName: image.icon)
                    .foregroundColor(image.foregroundColor)
            }
        
        VStack(alignment: .leading, spacing: Spacing.xs)
        {
            Text(alert.title)
                .font(AppFont.headline)
                .foregroundStyle(AppColor.textPrimary)
            
            Text("\(alert.message) • \(alert.date.alertTimestamp)")
                .font(AppFont.caption)
                .foregroundStyle(AppColor.textSecondary)
        }
         
        Spacer()
        Tag(text: tag.tagMessage, type: tag.tagType)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .cardStyle()
}

#Preview {
    
    StudentNotificationScreen()
}
