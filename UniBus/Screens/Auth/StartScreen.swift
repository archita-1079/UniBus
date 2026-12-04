//
//  StartScreen.swift
//  UniBus
//
//  Created by Super Charge 1 on 23/11/26.
//

import SwiftUI

struct StartScreen: View
{
    @State
    private var router = Router<AuthRoute>();
    
    var body: some View
    {
        NavigationStack(path: self.$router.path)
        {
            VStack
            {
                ZStack(alignment: .bottomLeading){
                    GeometryReader{
                        geometry in
                        let screenWidth = geometry.size.width
                        Color(AppColor.primary)
                            .ignoresSafeArea()
                            .overlay{
                                Circle()
                                    .fill(AppColor.accent)
                                    .frame(width: 380)
                                    .offset(x: screenWidth / 2, y: -screenWidth )
                            }
                            .overlay{
                                Circle()
                                    .fill(AppColor.primaryTint.opacity(0.2))
                                    .frame(width: 240)
                                    .offset(x: -screenWidth / 2, y: screenWidth / 3 )
                            }
                    }
                    
                    VStack(alignment: .leading, spacing: Spacing.lg){
                        VStack(alignment: .leading){
                            Text("Your Campus")
                            Text("Your Bus")
                            Text("No GuessWork.")
                                .foregroundColor(AppColor.accent)
                        }
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(AppColor.surface)
                        
                        VStack{
                            CButton(
                                text: "Continue As Student",
                                type: .accent,
                                action: { self.router.push(.studentsignin) }
                            );
                            CButton(
                                text: "Continue As Manager",
                                type: .secondary,
                                action: { self.router.push(.managersignin) }
                            );
                        }
                    }
                    .padding(.horizontal, Spacing.xl);
                }
            }
            .navigationDestination(for: AuthRoute.self, destination: destination);
        }
        .environment(router);
    }
    
    @ViewBuilder
    private func destination(for route: AuthRoute) -> some View
    {
        switch route
        {
        case .studentsignin:
            StudentSignIn();
        case .managersignin:
            ManagerSignIn();
        case .studentotp(let email):
            StudentSignInOTP(email: email);
        case .newpassword:
            ManagerSetANewPassword();
        case .bustop:
            StopSetupScreen();
        case .timings:
            WeeklyTimingScreen();
        case .departuretimes:
            DepartureTimesSetupScreen();
        case .pickupstops:
            PickupSpotsSetupScreen();
        case .uploadsheets:
            ManagerUploadSheets();
        }
    }
}

#Preview{
    let appState = AppState();
    StartScreen()
        .environment(appState);
}
