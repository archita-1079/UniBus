//
//  StudentSignIn.swift
//  UniBus
//
//  Created by Super Charge 1 on 26/11/26.
//

import SwiftUI

struct StudentSignIn: View
{
    @State
    private var email = ""
    
    let university: University? = nil;
    
    private func signIn() -> Void
    {
        /// Authentication Service call for student
        /// To be implemented later
        
        self.email = "";
    }
    
    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            VStack(alignment: .leading, spacing: Spacing.xs)
            {
                Text("Student Sign In")
                    .font(AppFont.largeTitle)
                Text("Enter your college mail")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textSecondary)
            }
            
            CTextField(title: "College Mail", placeholder: "123abc@college.ac.in", isSecure: false, text: self.$email, keyboardType: .emailAddress, icon: "envelope" )
            
            if let university = self.university
            {
                HStack
                {
                    Image(systemName: "checkmark")
                        .foregroundColor(AppColor.success)
                    
                    VStack(alignment: .leading)
                    {
                        Text("University Detected")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        Text(university.name)
                            .font(AppFont.headline)
                    }
                }
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColor.successTint)
                .cornerRadius(Radius.lg)
            }
            
            Spacer()
            
            CButton(text: "Send OTP", type: .primary, action: self.signIn )
        }
        .padding(.horizontal,Spacing.lg)
        .padding(.vertical,Spacing.md)
    }
}

#Preview {
    StudentSignIn()
}
