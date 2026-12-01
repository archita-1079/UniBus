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
    @Environment(AppState.self) private var appState;
    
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
                action: {
                    /// Directly going to onboarding: will change when backend implemented
                    self.appState.beginSession(
                        for: .init(
                            id: UUID(),
                            university: UUID(),
                            name: "Akshay Sharma",
                            email: self.email,
                            profile: .student(.init(timings: [[nil]]))
                        )
                    );
                    self.router.popToRoot();
                    self.router.push(.bustop);
                }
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
