//
//  ManagerChangePasswordScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerChangePasswordScreen: View
{
    @State
    private var oldPassword: String = "";
    @State
    private var newPassword: String = "";
    @State
    private var confirmPassword: String = "";
    
    var body: some View
    {
        VStack(spacing: Spacing.sm)
        {
            VStack(spacing: Spacing.sm)
            {
                Text("Change Password")
                    .screenTitle()
                    .foregroundStyle(AppColor.textPrimary);
                Text("Enter your old password, then create a new one.")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading);
            }
            
            VStack
            {
                CTextField(
                    title: "Old password",
                    placeholder: "********",
                    isSecure: true,
                    text: self.$oldPassword,
                    icon: "lock"
                );
                
                CTextField(
                    title: "New password",
                    placeholder: "********",
                    isSecure: true,
                    text: self.$newPassword,
                    icon: "lock"
                );
                
                CTextField(
                    title: "Confirm password",
                    placeholder: "********",
                    isSecure: true,
                    text: self.$confirmPassword,
                    icon: "lock"
                );
            }
            
            VStack(alignment: .leading, spacing: Spacing.sm)
            {
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: self.newPassword.count >= 10 ? "checkmark" : "xmark")
                        .foregroundStyle(self.newPassword.count >= 10 ? AppColor.success : AppColor.textSecondary);
                    Text("At least 10 characters")
                        .font(AppFont.caption);
                }
                
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: self.newPassword.rangeOfCharacter(from: .decimalDigits) != nil ? "checkmark" : "xmark")
                        .foregroundStyle(self.newPassword.rangeOfCharacter(from: .decimalDigits) != nil ? AppColor.success : AppColor.textSecondary);
                    Text("One number")
                        .font(AppFont.caption);
                }
                
                HStack(spacing: Spacing.md)
                {
                    Image(systemName: self.newPassword.rangeOfCharacter(from: .symbols.union(.punctuationCharacters)) != nil ? "checkmark" : "xmark")
                        .foregroundStyle(self.newPassword.rangeOfCharacter(from: .symbols.union(.punctuationCharacters)) != nil ? AppColor.success : AppColor.textSecondary);
                    Text("One symbol")
                        .font(AppFont.caption);
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(AppColor.surface)
            .cornerRadius(Radius.md);
            
            Spacer();
            
            CButton(
                text: "Save and continue",
                type: .primary,
                action: {() -> Void in}
            );
        }
        .screenStyle();
    }
}

#Preview
{    NavigationStack
    {
        ManagerChangePasswordScreen();
    }
}
