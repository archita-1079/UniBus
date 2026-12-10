//
//  ManagerSettingsScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//
import SwiftUI

struct ManagerSettingsScreen: View
{
    @Environment(AppState.self)
    private var appState;
    @Environment(Router<ManagerRoute>.self)
    private var router;
    
    @State
    private var showLogoutAlert: Bool = false
    @State private var autoExpire = true;
    @State private var darkMode = false;
    @State private var notifications = true;
    
    @State
    private var seatReportExpire: Int = 10
    @State
    private var destinationReportExpire: Int = 30
    @State
    private var flagRouteReport: Int = 1
    
    let seatTime = [10,15,20,25,30,35,40,45,50,55]
    let destinationTime = [30,60,90,120,155]
    let falseNumber = [1,2,3,4,5,6,7,8,9,10]
    
    var body: some View
    {
            VStack(alignment: .leading, spacing: Spacing.md)
            {
                Text("Settings")
                    .screenTitle();
                
                ScrollView(showsIndicators: false)
                {
                    VStack(alignment: .leading, spacing: Spacing.md)
                    {
                        Text("PRIVACY AND SECURITY")
                            .font(AppFont.captionStrong)
                            .foregroundStyle(AppColor.textSecondary);
                        Button
                        {
                            
                        } label: {
                            HStack(spacing: Spacing.md)
                            {
                                Image(systemName: "lock")
                                    .foregroundStyle(AppColor.primary)
                                    .frame(width: 44, height: 44)
                                    .background(AppColor.primaryTint, in: Circle());
                                
                                Text("Change password")
                                    .font(AppFont.headline);
                                
                                Spacer();
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(AppColor.textSecondary);
                            }
                            .cardStyle(padding: Spacing.md);
                        }
                        
                        Text("OPERATING RULES")
                            .font(AppFont.captionStrong)
                            .foregroundStyle(AppColor.textSecondary);
                        
                        HStack
                        {
                            Text("Seat reports expire after")
                                .font(AppFont.headline);
                            Spacer();
                            
                            Menu
                            {
                                Picker("",selection: $seatReportExpire)
                                {
                                    ForEach(seatTime, id: \.self)
                                    {
                                        time in
                                        Text("\(time) min")
                                    }
                                }
                            } label: {
                                HStack(spacing: 0)
                                {
                                    Tag(text: "\(seatReportExpire) min",type: .secondary)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(AppFont.captionStrong)
                                        .foregroundColor(AppColor.primary)
                                }
                                .padding(.trailing, Spacing.md)
                                .background(AppColor.primaryTint)
                                .cornerRadius(Radius.xl)
                            }
                            
                        }
                        .cardStyle(padding: Spacing.lg);
                        
                        HStack
                        {
                            Text("Destination reports expire after")
                                .font(AppFont.headline);
                            Spacer();
                            Menu
                            {
                                Picker("",selection: $destinationReportExpire)
                                {
                                    ForEach(destinationTime, id: \.self)
                                    {
                                        time in
                                        Text("\(time) min")
                                    }
                                }
                            } label: {
                                HStack(spacing: 0)
                                {
                                    var time: String {
                                        
                                        if destinationReportExpire >= 60
                                        {
                                            return "\(Double(destinationReportExpire)/60.0) hour"
                                        }
                                        
                                        return "\(self.destinationReportExpire) min"
                                    }
                                    Tag(text: time,type: .secondary)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(AppFont.captionStrong)
                                        .foregroundColor(AppColor.primary)
                                }
                                .padding(.trailing, Spacing.md)
                                .background(AppColor.primaryTint)
                                .cornerRadius(Radius.xl)
                            }
                        }
                        .cardStyle(padding: Spacing.lg);
                        
                        Text("MODERATION")
                            .font(AppFont.captionStrong)
                            .foregroundStyle(AppColor.textSecondary);
                        
                        HStack
                        {
                            Text("Flag route mismatch at")
                                .font(AppFont.headline);
                            Spacer();
                            Menu
                            {
                                Picker("",selection: $flagRouteReport)
                                {
                                    ForEach(falseNumber, id: \.self)
                                    {
                                        number in
                                        Text("\(number)")
                                    }
                                }
                            } label: {
                                HStack(spacing: 0)
                                {
                                    Tag(text: "\(flagRouteReport) false reports",type: .secondary)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(AppFont.captionStrong)
                                        .foregroundColor(AppColor.primary)
                                }
                                .padding(.trailing, Spacing.md)
                                .background(AppColor.primaryTint)
                                .cornerRadius(Radius.xl)
                            }
                        }
                        .cardStyle(padding: Spacing.lg);
                        
                        Toggle("Auto-expire outdated reports", isOn: self.$autoExpire)
                            .font(AppFont.headline)
                            .tint(AppColor.primary)
                            .cardStyle(padding: Spacing.lg);
                        
                        Text("OTHERS")
                            .font(AppFont.captionStrong)
                            .foregroundStyle(AppColor.textSecondary);
                        
                        Toggle("Dark mode", isOn: self.$darkMode)
                            .font(AppFont.headline)
                            .tint(AppColor.primary)
                            .cardStyle(padding: Spacing.lg);
                        
                        HStack
                        {
                            VStack(alignment: .leading, spacing: Spacing.xs)
                            {
                                Text("Notifications")
                                    .font(AppFont.headline);
                                Text(self.notifications ? "On" : "Off")
                                    .font(AppFont.body)
                                    .foregroundStyle(AppColor.textSecondary);
                            }
                            Spacer();
                            Toggle("", isOn: self.$notifications)
                                .labelsHidden()
                                .tint(AppColor.primary);
                        }
                        .cardStyle(padding: Spacing.lg);
                        
                        Button { self.showLogoutAlert = true } label: {
                            HStack(spacing: Spacing.md)
                            {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .frame(width: 44, height: 44)
                                    .background(AppColor.dangerTint, in: Circle());
                                
                                Text("Log out")
                                    .font(AppFont.headline);
                                
                                Spacer();
                            }
                            .foregroundStyle(AppColor.danger)
                            .cardStyle(padding: Spacing.md);
                        }
                        
                        Spacer();
                    }
                }
                .foregroundStyle(AppColor.danger)
                .cardStyle(padding: Spacing.md);
            }

            Spacer();
        }
        .alert("Log Out", isPresented: self.$showLogoutAlert)
        {
            Button("Log Out", role: .destructive)
            {
                self.router.popToRoot();
                self.appState.signOut();
            }
            Button("Cancel", role: .cancel) { }
        }
        .padding(Spacing.lg)
        .foregroundStyle(AppColor.textPrimary)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppColor.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar);
    }
}

#Preview
{
    NavigationStack
    {
        ManagerSettingsScreen()
    }
    .environment(AppState())
    .environment(Router<ManagerRoute>());
}
