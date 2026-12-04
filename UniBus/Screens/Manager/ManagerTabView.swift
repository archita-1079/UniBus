//
//  ManagerTabView.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerTabView: View
{
    var body: some View {
        
        NavigationStack
        {
            TabView {
                ManagerHomeScreen()
                    .tabItem { Label("Home", systemImage: "house.fill") }
                ManagerRoutesScreen()
                    .tabItem { Label("Route", systemImage: "point.bottomleft.forward.to.point.topright.scurvepath") }
                ManagerFleetScreen()
                    .tabItem { Label("Fleet", systemImage: "bus.fill") }
            }
            .navigationDestination(for: ManagerRoute.self, destination: self.destination)
            .tint(AppColor.primary)
        }
    }
    
    @ViewBuilder
    private func destination(for route: ManagerRoute) -> some View
    {
        switch route
        {
        case .profile:
            ManagerProfileScreen();
        default:
            ManagerHomeScreen();
        }
    }
}



#Preview
{
    ManagerTabView()
}
