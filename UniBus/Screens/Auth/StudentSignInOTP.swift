//
//  StudentSignInOTP.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

struct StudentSignInOTP: View
{
    @Environment(Router<AuthRoute>.self) private var router;
    
    private var email: String;
    
    init(email: String)
    {
        self.email = email;
    }
    
    var body: some View
    {
        VStack
        {
            Text("Enter OTP, \(self.email)");
            
            Spacer();
            
            CButton(
                text: "Verify and continue",
                type: .primary,
                action: {() -> Void in}
            );
            
            CButton(
                text: "Wrong email? Go back",
                type: .text,
                action: {
                    self.router.pop();
                }
            );
        }
        .padding(Spacing.lg)
        .navigationBarBackButtonHidden(true);
    }
}
