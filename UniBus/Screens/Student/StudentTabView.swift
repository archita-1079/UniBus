//
//  StudentTabView.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct StudentTabView: View
{
    @State private var router = Router<StudentRoute>();
    
    var body: some View {
        
        NavigationStack(path: self.$router.path)
        {
            TabView {
                StudentHomeScreen()
                    .tabItem { Label("Home", systemImage: "bus.fill") }
                StudentProfileScreen()
                    .tabItem { Label("Profile", systemImage: "person.circle") }
            }
            .navigationDestination(for: StudentRoute.self, destination: destination)
            .tint(AppColor.primary)
        }
        .environment(router)
    }
    
    @ViewBuilder
    private func destination(for route: StudentRoute) -> some View
    {
        switch route
        {
        case .addbusinfo:
            AddBusInfoScreen()
        //case .reportsend:
            //ReportSentScreen()
       // case .sharingbuslocation:
           // SharingBusScreen()
        case .busontheway:
            BusOnTheWayDetailScreen()
        case .busboarding(let trip):
            BusBoardingDetailScreen(trip: trip)
        case .busgone:
            BusGoneDetailScreen()
        case .alert:
            StudentNotificationScreen()
        case .profile:
            StudentProfileScreen()
        case .schedule:
            StudentScheduleScreen()
        case .contribution:
            StudentContributionScreen()
        case .privacyandnotification:
            StudentPrivacyAndNorificationScreen()
        case .commute:
            StudentCommuteScreen()
       // case .saveroute:
        default:
            StudentHomeScreen()
        }
        
    }
}
#Preview
{
    let appState = AppState();
    StudentTabView()
        .environment(appState);
}
