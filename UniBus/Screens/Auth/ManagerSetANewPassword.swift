//
//  ManagerSetANewPassword.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

struct ManagerSetANewPassword: View
{
    @Environment(Router<AuthRoute>.self) private var router;
    
    @State
    private var newPassword: String = "";
    @State
    private var confirmPassword: String = "";
    
    @State
    private var haveTenCharacters: Bool = false;
    @State
    private var haveANumber: Bool = false;
    @State
    private var haveSymbol: Bool = false;
    
    private func validatePassword() -> Void
    {
        self.haveTenCharacters = self.newPassword.count >= 10;

        self.haveANumber = self.newPassword.range(
            of: #"\d"#,
            options: .regularExpression
        ) != nil;

        self.haveSymbol = self.newPassword.range(
            of: #"[!@#$%^&*(),.?\":{}|<>_\-+=/\\\[\]~`';]"#,
            options: .regularExpression
        ) != nil;
    }
    
    private var passwordsMatch: Bool
    {
        !self.confirmPassword.isEmpty &&
        self.newPassword == self.confirmPassword;
    }

    private var isPasswordValid: Bool
    {
        self.haveTenCharacters &&
        self.haveANumber &&
        self.haveSymbol &&
        self.passwordsMatch;
    }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text("Set a new password")
                .font(AppFont.largeTitle);
            
            CTextField(
                title: "New Password",
                placeholder: "********",
                isSecure: true,
                text: self.$newPassword
            );
            
            CTextField(
                title: "Confirm Password",
                placeholder: "********",
                isSecure: true,
                text: self.$confirmPassword
            );
            
            VStack(alignment: .leading, spacing: Spacing.sm)
            {
                HStack
                {
                    Image(systemName: self.haveTenCharacters ? "checkmark" : "xmark")
                        .bold();
                    Text("At least 10 characters");
                }
                .foregroundStyle(self.haveTenCharacters ? AppColor.success : AppColor.textSecondary);
                
                HStack
                {
                    Image(systemName: self.haveANumber ? "checkmark" : "xmark")
                        .bold();
                    Text("One number");
                }
                .foregroundStyle(self.haveANumber ? AppColor.success : AppColor.textSecondary);
                
                HStack
                {
                    Image(systemName: self.haveSymbol ? "checkmark" : "xmark")
                        .bold();
                    Text("One symbol");
                }
                .foregroundStyle(self.haveSymbol ? AppColor.success : AppColor.textSecondary);
            }
            .font(AppFont.body)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.lg)
            .background(AppColor.background)
            .cornerRadius(Radius.lg)
            
            Spacer();
            
            CButton(
                text: "Save and continue",
                type: .primary,
                action: {
                    self.router.popToRoot();
                    self.router.push(.departuretimes);
                }
            );
        }
        .onChange(of: self.newPassword, {
            self.validatePassword();
        })
        .padding(Spacing.lg)
        .navigationBarBackButtonHidden(true);
    }
}
