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
    
    var university: University? = nil;
    
    @Environment(Router<AuthRoute>.self) private var router;
    
    private func sendOTP() -> Void
    {
        let emailRegex = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#;
        if nil == self.email.range(
            of: emailRegex,
            options: .regularExpression
        ) { /// Invalid email
            return;
        }

        /// To be implemented: send otp service call
        self.router.push(.studentotp(email: self.email));
    }
    
    private mutating func getUniversity() -> Void
    {
        /// To be implemented: get university name according to the email provided
        
        self.university = University(id: UUID(), name: "Graphic Era University", emailDomains: ["geu.ac.in"], departureTimings: ["Hello"] as! [Time], pickupStops: ["Hello"], managers: [UUID()]);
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
            
            CTextField(
                title: "College Mail",
                placeholder: "123abc@college.ac.in",
                isSecure: false,
                text: self.$email,
                keyboardType: .emailAddress,
                icon: "envelope"
            );
            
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
            
            CButton(
                text: "Send OTP",
                type: .primary,
                action: {
                    self.sendOTP();
                }
            );
        }
        .padding(.horizontal,Spacing.lg)
        .padding(.vertical,Spacing.md)
    }
}

#Preview
{
    let authRoute = Router<AuthRoute>();
    StudentSignIn()
        .environment(authRoute);
}
