//
//  ManagerSettingsScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerSettingsScreen: View
{ @Environment(AppState.self) private var appState;
    @Environment(\.dismiss) private var dismiss;

    @State private var autoExpire = true;
    @State private var darkMode = false;
    @State private var notifications = true;
    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.md)
        {
            Text("Settings")
                .screenTitle();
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
                                                Text("30 minutes")
                                                    .font(AppFont.captionStrong)
                                                    .foregroundStyle(AppColor.primary)
                                                    .padding(.horizontal, Spacing.md)
                                                    .padding(.vertical, Spacing.xs)
                                                    .background(AppColor.primaryTint, in: Capsule());
                                            }
                                            .cardStyle(padding: Spacing.lg);

                                            HStack
                                            {
                                                Text("Destination reports expire after")
                                                    .font(AppFont.headline);
                                                Spacer();
                                                Text("2 hours")
                                                    .font(AppFont.captionStrong)
                                                    .foregroundStyle(AppColor.primary)
                                                    .padding(.horizontal, Spacing.md)
                                                    .padding(.vertical, Spacing.xs)
                                                    .background(AppColor.primaryTint, in: Capsule());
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
                                                Text("3 false reports")
                                                    .font(AppFont.captionStrong)
                                                    .foregroundStyle(AppColor.primary)
                                                    .padding(.horizontal, Spacing.md)
                                                    .padding(.vertical, Spacing.xs)
                                                    .background(AppColor.primaryTint, in: Capsule());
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

                                            Button { self.appState.signOut(); } label: {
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
                                        .padding(Spacing.lg)
                                        .foregroundStyle(AppColor.textPrimary)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                                    .environment(AppState());
                                }
#Preview
{
    NavigationStack
    {
        ManagerSettingsScreen()
    }
    .environment(AppState());
}
