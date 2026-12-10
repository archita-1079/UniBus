//
//  ManagerTabView.swift
//  UniBus
//
//  Created by Super Charge 1 on 04/12/26.
//

import SwiftUI

struct ManagerTabView: View
{
    @State private var router = Router<ManagerRoute> ();
    
    var body: some View {
        
        NavigationStack(path: self.$router.path)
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
        .environment(router)
    }
    
    @ViewBuilder
    private func destination(for route: ManagerRoute) -> some View
    {
        switch route
        {
        case .profile:
            ManagerProfileScreen();
        case .fixassignment:
            FixAssignmentScreen()
        case .addoreditassignment(let type):
            AddOrEditAssignmentScreen(type: type)
            
        case .route:
            ManagerRoutesScreen()
        case .routedetail(let data):
            ManagerRouteDetailScreen(data: data)
        case .addoreditroute(let type):
            ManagerRouteAddNewOrEditScreen(type: type)
            
        case .fleet:
            ManagerFleetScreen()
        case .busdetail(let data):
            ManagerBusDetailScreen(data: data);
        case .addoreditbus(type: let type):
            ManagerAddBusOrEditScreen(type: type);
        //case .review:
            
        case .createnewmanager:
            CreateNewManagerScreen()
        case .insights:
            InsightsScreen()
        case .activity:
            ManagerActivityScreen()
        case .settings:
            ManagerSettingsScreen()
        case .departuretimings:
            DepartureTimingsScreen()
        case .pickupstops:
            PickupSpotsScreen()
        case .uploadexcel:
            ManagerUploadExcelSheetScreen()
        case .exportexcel:
            ManagerExportScreen()
        case .changepassword:
            ManagerChangePasswordScreen()
        default:
            ManagerHomeScreen();
        }
    }
}



#Preview
{
    ManagerTabView()
        .environment(AppState())
}
