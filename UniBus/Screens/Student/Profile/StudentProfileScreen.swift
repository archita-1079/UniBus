//
//  StudentProfile.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct StudentProfileScreen: View
{
    @Environment(AppState.self)
    private var appState;
    @Environment(Router<StudentRoute>.self)
    private var router;
    
    @State
    private var showLogoutAlert: Bool = false
    
    var body: some View
    {
        VStack(spacing: Spacing.md)
        {
            Text("Profile")
                .screenTitle();
            
            HStack(spacing: Spacing.lg)
            {
                Text("S")
                    .frame(width: 60, height: 60)
                    .background(AppColor.primary)
                    .foregroundStyle(AppColor.surface)
                    .font(AppFont.title)
                    .cornerRadius(90);
                
                VStack(alignment: .leading, spacing: Spacing.xs)
                {
                    Text("Student Name")
                        .font(AppFont.title)
                        .foregroundStyle(AppColor.textPrimary);
                    Text("240233@geu.ac.in")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textPrimary);
                    Tag(text: "Graphic Era University", type: .accent);
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle();
            
            ProfileItem(
                icon: "clock",
                title: "Schedule",
                subTitle: "Mon-Fri • 7:15 AM and 6:00 PM",
                showArrow: true
            )
            .onTapGesture{
                self.router.push(.schedule)
            };
            
            ProfileItem(
                icon: "point.topleft.down.to.point.bottomright.curvepath",
                title: "My Commute",
                subTitle: "2 routes saved",
                showArrow: true
            )
            .onTapGesture{
                self.router.push(.commute)
            };
            
            ProfileItem(
                icon: "location",
                title: "Location",
                subTitle: "Off • Tap a bus to start sharing",
                showArrow: true
            );
            
            ProfileItem(
                icon: "star",
                title: "My Contributions",
                subTitle: "14 reports • 46 points",
                showArrow: true
            )
            .onTapGesture{
                self.router.push(.contribution)
            };
            
            ProfileItem(
                icon: "shield",
                title: "Privacy and notifications",
                showArrow: true
            )
            .onTapGesture{
                self.router.push(.privacyandnotification)
            };
            
            ProfileItem(
                icon: "rectangle.portrait.and.arrow.forward",
                title: "Logout",
                type: .danger
            )
            .onTapGesture {
                self.showLogoutAlert = true
            };
            
            Spacer();
        }
        .alert("Log Out", isPresented: self.$showLogoutAlert)
        {
            Button("Log Out", role: .destructive)
            {
                self.router.popToRoot()
                self.appState.signOut()
                
                self.showLogoutAlert = false
            }
            Button("Cancel",role: .cancel)
            {
                self.showLogoutAlert = false
            }
        }
        .padding(Spacing.lg)
        .background(AppColor.background);
    }
}

//#Preview
//{
//    StudentProfileScreen()
//        .environment(Router<StudentRoute>());
//}
