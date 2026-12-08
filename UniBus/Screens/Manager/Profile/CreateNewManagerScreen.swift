//
//  CreateNewManagerScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct CreateNewManagerScreen: View
{
    @State
    private var name: String = "";
    @State
    private var email: String = "";
    @State
    private var password: String = "";
    @State
    private var confirmPassword: String = "";
    
    var body: some View
    {
        VStack(spacing: Spacing.lg)
        {
            VStack(spacing: Spacing.sm)
            {
                Text("Create new manager")
                    .screenTitle()
                    .foregroundStyle(AppColor.textPrimary);
                Text("Just add the email and password. They will not be able to create new transport managers.")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary);
            }
            
            VStack
            {
                CTextField(
                    title: "Name",
                    placeholder: "Ramesh",
                    isSecure: false,
                    text: self.$name,
                    icon: "person"
                );
                
                CTextField(
                    title: "Email",
                    placeholder: "abc@gmail.com",
                    isSecure: false,
                    text: self.$email,
                    icon: "envelope"
                );
                
                CTextField(
                    title: "Password",
                    placeholder: "********",
                    isSecure: true,
                    text: self.$password,
                    icon: "lock"
                );
                
                CTextField(
                    title: "Confirm Password",
                    placeholder: "********",
                    isSecure: true,
                    text: self.$confirmPassword,
                    icon: "lock"
                );
            }
            
            HStack(spacing: Spacing.md)
            {
                Image(systemName: "lock")
                    .foregroundStyle(AppColor.warning);
                Text("The new manager will set their own password on first login")
                    .font(AppFont.caption);
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(AppColor.warningTint)
            .cornerRadius(Radius.md);
            
            Spacer();
            
            CButton(
                text: "Create new transport manager",
                type: .primary,
                action: {() -> Void in}
            );
        }
        .screenStyle();
    }
}

#Preview
{
    CreateNewManagerScreen();
}
