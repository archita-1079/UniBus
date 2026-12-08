//
//  StudentPrivacyAndNorificationScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 08/12/26.
//

import SwiftUI

struct StudentPrivacyAndNorificationScreen: View
{
    @State private var isLocation: Bool = false
    @State private var isAlert: Bool = false
    @State private var isReminder: Bool = false
    @State private var isUpdate: Bool = false
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
            Text("Privacy and Notifications")
                .screenTitle()
            
            Section
            {
                CToggle(isOn: $isLocation, title: "Allow Location While Using The App", subTitle: "Needed to share a bus location")
            } header: {
                Text("LOCATION")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
            }
            Section
            {
                CToggle(isOn: $isAlert, title: "Official Alerts", subTitle: "Route or Pickup Changes")
                CToggle(isOn: $isReminder, title: "Departure Reminders", subTitle: "10 mins before")
                CToggle(isOn: $isUpdate, title: "Report Updates", subTitle: "When others confirm your reports")
            } header: {
                Text("NOTIFICATION")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
            }
            
            Spacer()
        }
        .screenStyle()
    }
}

#Preview
{
    StudentPrivacyAndNorificationScreen()
}
